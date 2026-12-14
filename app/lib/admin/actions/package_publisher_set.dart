// Copyright (c) 2024, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:pub_dev/database/database.dart';
import 'package:pub_dev/database/schema.dart';
import 'package:pub_dev/package/backend.dart';
import 'package:pub_dev/publisher/backend.dart';
import 'package:typed_sql/typed_sql.dart';

import 'actions.dart';

final packagePublisherSet = AdminAction(
  name: 'package-publisher-set',
  summary: 'Sets the publisher for a package.',
  description: 'Sets a new `publisherId` for a `package`.',
  options: {
    'package': 'The package to be updated.',
    'publisher': 'The `publisherId` to set.',
  },
  invoke: (options) async {
    final packageName = options['package'];
    final publisherId = options['publisher'];

    if (packageName == null) {
      throw InvalidInputException('Missing --package argument.');
    }
    if (publisherId == null) {
      throw InvalidInputException('Missing --publisher argument.');
    }

    final package = await packageBackend.lookupPackageRow(packageName);
    if (package == null) {
      throw NotFoundException.resource(packageName);
    }
    final publisher = await publisherBackend.lookupPublisher(publisherId);
    if (publisher == null || !publisher.isVisible) {
      throw InvalidInputException(
        'Publisher `$publisherId` does not exist or is not visible.',
      );
    }
    final currentPublisherId = package.publisherId;
    if (currentPublisherId != publisherId) {
      await primaryDatabase.transactWithRetry(serializable: true, (db) async {
        final pkg = await db.packages.byKey(packageName).fetch();
        if (pkg == null) {
          throw NotFoundException.resource(packageName);
        }
        await packageBackend.updatePackageInTx(
          db,
          pkg,
          publisherId: publisherId,
        );
        // publisher-owned packages have no uploaders
        await packageBackend.setPackageUploaders(db, packageName, const []);
      });
      await purgePublisherCache(publisherId);
      triggerPackagePostUpdates(
        packageName,
        skipReanalysis: true,
        skipArchiveExport: true,
      );
      if (currentPublisherId != null) {
        await purgePublisherCache(currentPublisherId);
      }
    }

    final pkg = await packageBackend.lookupPackageRow(packageName);
    return {
      'before': {'publisherId': currentPublisherId},
      'after': {'publisherId': pkg!.publisherId},
    };
  },
);
