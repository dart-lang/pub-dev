// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:pub_dev/database/database.dart';
import 'package:pub_dev/database/schema.dart';
import 'package:pub_dev/package/backend.dart';
import 'package:pub_dev/package/models.dart';
import 'package:typed_sql/typed_sql.dart';

/// Updates the SQL row of [name] with the provided values.
Future<void> updatePackageInSql(
  String name, {
  List<String>? uploaders,
  bool? isDiscontinued,
  bool? isModerated,
  bool? isUnlisted,
  void Function(PublishingConfig config)? publishingConfig,
}) async {
  await primaryDatabase.transactWithRetry(serializable: true, (db) async {
    final p = (await db.packages.byKey(name).fetch())!;
    if (uploaders != null) {
      await packageBackend.setPackageUploaders(db, name, uploaders);
    }
    await packageBackend.updatePackageInTx(
      db,
      p,
      isDiscontinued: isDiscontinued,
      isModerated: isModerated,
      isUnlisted: isUnlisted,
      publishingConfig: publishingConfig == null
          ? null
          : (p.publishingConfig!..also(publishingConfig)),
    );
  });
}

/// Updates the latest* version fields of the SQL row of [name].
Future<void> updatePackageLatestInSql(
  String name, {
  String? latestVersion,
  bool clearPreview = false,
  DateTime? lastVersionPublishedAt,
}) async {
  await primaryDatabase.transactWithRetry(serializable: true, (db) async {
    final p = (await db.packages.byKey(name).fetch())!;
    await db.packages
        .byKey(name)
        .update(
          (_, set) => set(
            latestVersion: (latestVersion ?? p.latestVersion).asExpr,
            latestPreviewVersion:
                (clearPreview ? null : p.latestPreviewVersion).asExpr,
            latestPreviewPublishedAt:
                (clearPreview ? null : p.latestPreviewPublishedAt).asExpr,
            lastVersionPublishedAt:
                (lastVersionPublishedAt ?? p.lastVersionPublishedAt).asExpr,
          ),
        )
        .execute();
  });
}

extension<T> on T {
  T also(void Function(T value) fn) {
    fn(this);
    return this;
  }
}

/// Returns the uploaders of the package from SQL.
Future<List<String>> packageUploaders(String name) =>
    packageBackend.lookupPackageUploaders(name);
