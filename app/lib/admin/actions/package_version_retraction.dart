// Copyright (c) 2024, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:pub_dev/account/agent.dart';
import 'package:pub_dev/admin/actions/actions.dart';
import 'package:pub_dev/database/database.dart';

import '../../package/backend.dart';

final packageVersionRetraction = AdminAction(
  name: 'package-version-retraction',
  options: {
    'package': 'name of the package',
    'version': 'version to update',
    'set-retracted': 'true/false, whether to retract the package version',
  },
  summary: 'Update retraction status for a package version',
  description: '''
This action will view/update retraction status for a package version.
The `package` option specifies which package, and the `version` option specifies
which version.

If the `set-retracted` option is not specified, this will return current status.
Otherwise, it will set the package version as retracted depending on the
value of `set-retracted`, which should either be `true` or `false`.
''',
  invoke: (args) async {
    final packageName = args['package'];
    if (packageName == null) {
      throw InvalidInputException('Missing --package argument.');
    }
    final version = args['version'];
    if (version == null) {
      throw InvalidInputException('Missing --version argument.');
    }
    final isRetracted = switch (args['set-retracted']) {
      'true' => true,
      'false' => false,
      null => null,
      _ => throw InvalidInputException('Invalid --set-retracted'),
    };

    if (!await packageBackend.packageExists(packageName)) {
      throw NotFoundException.resource(packageName);
    }

    final packageVersion = await packageBackend.lookupPackageVersion(
      packageName,
      version,
    );
    if (packageVersion == null) {
      throw NotFoundException.resource(version);
    }
    final before = {
      'package': packageVersion.package,
      'version': packageVersion.version,
      'isRetracted': packageVersion.isRetracted,
    };
    if (isRetracted == null) {
      return {'before': before};
    }

    var changed = false;
    final after = await primaryDatabase.transactWithRetry(serializable: true, (
      db,
    ) async {
      changed = false;
      final p = await packageBackend.lookupPackageDraft(db, packageName);
      if (p == null) {
        throw NotFoundException.resource(packageName);
      }
      final pv = await packageBackend.lookupVersionDraft(
        db,
        packageName,
        packageVersion.version,
      );
      if (pv == null) {
        throw NotFoundException.resource(version);
      }
      if (pv.isNotVisible) {
        throw ModeratedException.packageVersion(packageName, version);
      }

      if (isRetracted != pv.isRetracted) {
        await packageBackend.doUpdateRetractedStatus(
          db,
          SupportAgent(),
          p,
          pv,
          isRetracted,
        );
        changed = true;
      }
      return {
        'package': pv.package,
        'version': pv.version,
        'isRetracted': pv.isRetracted,
      };
    });
    if (changed) {
      await packageBackend.mirrorPackageToDatastore(
        packageName,
        versions: [packageVersion.version],
      );
    }
    triggerPackagePostUpdates(packageName);

    return {'before': before, 'after': after};
  },
);
