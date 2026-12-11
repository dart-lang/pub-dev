// Copyright (c) 2021, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:logging/logging.dart';
import 'package:pub_dev/account/backend.dart';
import 'package:pub_dev/account/models.dart';
import 'package:pub_dev/admin/backend.dart';
import 'package:pub_dev/audit/models.dart';
import 'package:pub_dev/package/backend.dart';
import 'package:pub_dev/package/models.dart';
import 'package:pub_dev/publisher/backend.dart';
import 'package:pub_dev/service/email/models.dart';
import 'package:pub_dev/shared/datastore.dart';

final _logger = Logger('backfill_new_fields');

/// Backfills new fields that are introduced in a release.
///
/// Fields should be added here as they are added to the models.
/// CHANGELOG.md must be updated with the new fields, and the next
/// release could remove the backfill from here.
Future<void> backfillNewFields() async {
  // NOTE: Keep this around until the User Datastore copy is removed.
  _logger.info('Backfilling users in Datastore...');
  await accountBackend.backfillDatastoreFromSql();

  // NOTE: Keep this around until Publisher and PublisherMember are migrated to use SQL.
  _logger.info('Backfilling publishers and publisher members...');
  await publisherBackend.syncPublishersToDatastore();

  // NOTE: Keep this around until the Package Datastore copies are removed.
  _logger.info(
    'Backfilling packages, package versions and assets in Datastore...',
  );
  await packageBackend.backfillDatastoreFromSql();

  // NOTE: Keep this around until the Like Datastore entities are gone.
  _logger.info('Deleting Like entities from Datastore...');
  await dbService.deleteWithQuery<Like>(dbService.query<Like>());

  // NOTE: Keep this around until the ModerationCase Datastore copy is removed.
  _logger.info('Backfilling moderation cases in Datastore...');
  await adminBackend.backfillModerationCasesDatastoreFromSql();

  // NOTE: Keep this around until the OutgoingEmail and AuditLogRecord Datastore entities are gone.
  _logger.info('Deleting OutgoingEmail entities from Datastore...');
  await dbService.deleteWithQuery<OutgoingEmail>(
    dbService.query<OutgoingEmail>(),
  );
  _logger.info('Deleting AuditLogRecord entities from Datastore...');
  await dbService.deleteWithQuery<AuditLogRecord>(
    dbService.query<AuditLogRecord>(),
  );

  // NOTE: Keep this around until the ModeratedPackage Datastore entities are gone.
  _logger.info('Deleting ModeratedPackage entities from Datastore...');
  await dbService.deleteWithQuery<ModeratedPackage>(
    dbService.query<ModeratedPackage>(),
  );
}
