// Copyright (c) 2024, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:clock/clock.dart';
import 'package:pub_dev/database/database.dart';
import 'package:pub_dev/package/backend.dart';

import 'actions.dart';

final packageDiscontinue = AdminAction(
  name: 'package-discontinue',
  summary: 'Sets the package discontinued.',
  description: '''
Sets the `Package.isDiscontinued` and `Package.replacedBy` properties.
''',
  options: {
    'package': 'The package to be discontinued.',
    'value': 'The value to set (defaults to true).',
    'replaced-by':
        'The Package.replacedBy field (if not set will be set to `null`).',
  },
  invoke: (options) async {
    final package = options['package'];
    InvalidInputException.check(
      package != null && package.isNotEmpty,
      '`package` must be given',
    );
    final value = options['value'] ?? 'true';
    InvalidInputException.checkAnyOf(value, 'value', ['true', 'false']);
    final valueToSet = value == 'true';

    if (!await packageBackend.packageExists(package!)) {
      throw NotFoundException.resource(package);
    }

    final replacedBy = options['replaced-by'];
    if (replacedBy != null) {
      if (!await packageBackend.packageExists(replacedBy)) {
        throw NotFoundException('Replacing package "$replacedBy" not found.');
      }
    }

    final info = await primaryDatabase.transactWithRetry(serializable: true, (
      db,
    ) async {
      final pkg = await packageBackend.lookupPackageDraft(db, package);
      if (pkg == null) {
        throw NotFoundException.resource(package);
      }
      pkg.isDiscontinued = valueToSet;
      pkg.replacedBy = valueToSet ? replacedBy : null;
      pkg.updated = clock.now().toUtc();
      await packageBackend.writePackageDraft(db, pkg);
      return pkg;
    });
    await packageBackend.mirrorPackageToDatastore(package);

    return {
      'package': {
        'name': info.name,
        'isDiscontinued': info.isDiscontinued,
        'replacedBy': info.replacedBy,
      },
    };
  },
);
