// Copyright (c) 2024, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:_pub_shared/utils/sdk_version_cache.dart';
import 'package:clock/clock.dart';
import 'package:typed_sql/typed_sql.dart';

import '../../database/database.dart';
import '../../database/schema.dart';
import '../../package/backend.dart';
import '../../scorecard/backend.dart';
import '../../shared/utils.dart' show canonicalizeVersion;
import '../../shared/versions.dart';
import '../backend.dart';
import '../models.dart';
import 'actions.dart';

final moderatePackageVersion = AdminAction(
  name: 'moderate-package-version',
  summary:
      'Set the moderated flag on a package version (making it not visible).',
  description: '''
Set the moderated flag on a package version (updating the flag and the timestamp).
''',
  options: {
    'case':
        'The caseId of the moderation case that this action is part of (or `none`).',
    'package': 'The package name to be moderated',
    'version': 'The version to be moderated',
    'state':
        'Set moderated state true / false. Returns current state if omitted.',
    'note': 'Optional note to store (internal).',
  },
  invoke: (options) async {
    final caseId = options['case'];

    final package = options['package'];
    final version = options['version'];
    final state = options['state'];
    final note = options['note'];

    final refCase = await adminBackend
        .loadAndVerifyModerationCaseForAdminAction(caseId);

    final result = await adminMarkPackageVersionVisibility(
      package,
      version,
      state: state,
      whenUpdating: (db, v, valueToSet) => db.packageVersions
          .byKey(v.package, v.version)
          .update(
            (_, set) => set(
              isModerated: valueToSet.asExpr,
              moderatedAt: (valueToSet ? clock.now().toUtc() : null).asExpr,
            ),
          )
          .execute(),
      valueFn: (v) => {
        'isModerated': v.isModerated,
        'moderatedAt': v.moderatedAt?.toIso8601String(),
      },
      // The case log is updated right after the package version is stored: a
      // failure here can be repaired by re-running the action.
      afterUpdate: (valueToSet) async {
        if (refCase != null) {
          await adminBackend.appendModerationActionLog(
            refCase.caseId,
            ModerationSubject.package(package!, version!).fqn,
            valueToSet ? ModerationAction.apply : ModerationAction.revert,
            note,
          );
        }
      },
    );
    return result;
  },
);

/// Changes the moderated or the admin-deleted flag and timestamp on a [package] [version].
Future<Map<String, dynamic>> adminMarkPackageVersionVisibility(
  String? package,
  String? version, {

  /// `true`, `false` or `null`
  required String? state,

  /// The updates to apply during the transaction.
  required Future<void> Function(
    Database<PrimarySchema> db,
    PackageVersionRow v,
    bool valueToSet,
  )
  whenUpdating,

  /// The debug information to return.
  required Map Function(PackageVersionRow v) valueFn,

  /// Called right after the updated package version is stored, before the
  /// post-update triggers.
  Future<void> Function(bool valueToSet)? afterUpdate,
}) async {
  InvalidInputException.check(
    package != null && package.isNotEmpty,
    'package must be given',
  );
  InvalidInputException.check(
    version != null && version.isNotEmpty,
    'version must be given',
  );

  bool? valueToSet;
  switch (state) {
    case 'true':
      valueToSet = true;
      break;
    case 'false':
      valueToSet = false;
      break;
  }

  if (!await packageBackend.packageExists(package!)) {
    throw NotFoundException.resource(package);
  }
  final canonicalVersion = canonicalizeVersion(version!);
  final pv = canonicalVersion == null
      ? null
      : await packageBackend.lookupPackageVersion(package, canonicalVersion);
  if (pv == null) {
    throw NotFoundException.resource('$package $version');
  }

  PackageVersionRow? pv2;
  if (valueToSet != null) {
    final currentDartSdk = await getCachedDartSdkVersion(
      lastKnownStable: toolStableDartSdkVersion,
    );
    final currentFlutterSdk = await getCachedFlutterSdkVersion(
      lastKnownStable: toolStableFlutterSdkVersion,
    );
    pv2 = await primaryDatabase.transactWithRetry(serializable: true, (
      db,
    ) async {
      final v = await db.packageVersions
          .byKey(package, canonicalVersion!)
          .fetch();
      if (v == null) {
        throw NotFoundException.resource('$package $version');
      }
      await whenUpdating(db, v, valueToSet!);

      // Update references to latest versions.
      await packageBackend.refreshLatestVersions(
        db,
        package,
        dartSdkVersion: currentDartSdk.semanticVersion,
        flutterSdkVersion: currentFlutterSdk.semanticVersion,
        force: true,
      );

      return (await db.packageVersions
          .byKey(package, canonicalVersion)
          .fetch())!;
    });
    await afterUpdate?.call(valueToSet);

    await triggerPackagePostUpdates(package, exportForceDelete: true).future;

    await purgeScorecardData(package, version, isLatest: true);
  }

  return {
    'package': package,
    'version': pv.version,
    'before': valueFn(pv),
    if (pv2 != null) 'after': valueFn(pv2),
  };
}
