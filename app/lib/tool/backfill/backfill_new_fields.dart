// Copyright (c) 2021, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:logging/logging.dart';
import 'package:pub_dev/account/models.dart';
import 'package:pub_dev/admin/models.dart';
import 'package:pub_dev/audit/models.dart';
import 'package:pub_dev/database/database.dart';
import 'package:pub_dev/database/schema.dart';
import 'package:pub_dev/package/models.dart';
import 'package:pub_dev/publisher/models.dart';
import 'package:pub_dev/service/email/models.dart';
import 'package:pub_dev/service/security_advisories/models.dart';
import 'package:pub_dev/shared/datastore.dart';
import 'package:typed_sql/typed_sql.dart';

final _logger = Logger('backfill_new_fields');

/// Backfills new fields that are introduced in a release.
///
/// Fields should be added here as they are added to the models.
/// CHANGELOG.md must be updated with the new fields, and the next
/// release could remove the backfill from here.
Future<void> backfillNewFields() async {
  // NOTE: Keep this around until the Datastore entities are gone.
  //
  // For each kind, the keys known from the SQL tables are deleted first
  // (keys-only reads, without fetching the Datastore entities). The Datastore
  // query + delete afterwards removes whatever was left behind.
  final root = dbService.emptyKey;

  await _deleteKind<Consent>(
    'Consent',
    _keys<String>(
      '',
      (db, after, n) => db.consents
          .where((r) => r.id.greaterThanValue(after))
          .orderBy((r) => [(r.id, Order.ascending)])
          .limit(n)
          .select((r) => (r.id,))
          .fetch(),
      (id) => id,
      (id) => root.append(Consent, id: id),
    ),
  );

  await _deleteKind<Like>(
    'Like',
    _keys<(String, String)>(
      ('', ''),
      (db, a, n) => db.packageLikes
          .where(
            (l) =>
                (l.userId > toExpr(a.$1)) |
                (l.userId.equalsValue(a.$1).asNotNull() &
                    (l.package > toExpr(a.$2))),
          )
          .orderBy(
            (l) => [(l.userId, Order.ascending), (l.package, Order.ascending)],
          )
          .limit(n)
          .select((l) => (l.userId, l.package))
          .fetch(),
      (r) => r,
      (r) => root.append(User, id: r.$1).append(Like, id: r.$2),
    ),
  );

  await _deleteKind<OutgoingEmail>(
    'OutgoingEmail',
    _keys<String>(
      '',
      (db, after, n) => db.outgoingEmails
          .where((r) => r.id.greaterThanValue(after))
          .orderBy((r) => [(r.id, Order.ascending)])
          .limit(n)
          .select((r) => (r.id,))
          .fetch(),
      (id) => id,
      (id) => root.append(OutgoingEmail, id: id),
    ),
  );

  await _deleteKind<AuditLogRecord>(
    'AuditLogRecord',
    _keys<String>(
      '',
      (db, after, n) => db.auditLogRecords
          .where((r) => r.id.greaterThanValue(after))
          .orderBy((r) => [(r.id, Order.ascending)])
          .limit(n)
          .select((r) => (r.id,))
          .fetch(),
      (id) => id,
      (id) => root.append(AuditLogRecord, id: id),
    ),
  );

  await _deleteKind<ModeratedPackage>(
    'ModeratedPackage',
    _keys<String>(
      '',
      (db, after, n) => db.packageTombstones
          .where((r) => r.name.greaterThanValue(after))
          .orderBy((r) => [(r.name, Order.ascending)])
          .limit(n)
          .select((r) => (r.name,))
          .fetch(),
      (name) => name,
      (name) => root.append(ModeratedPackage, id: name),
    ),
  );

  _logger.info('Deleting PackageVersionInfo entities from Datastore...');
  await dbService.deleteWithQuery<PackageVersionInfo>(
    dbService.query<PackageVersionInfo>(),
  );

  await _deleteKind<SecurityAdvisory>(
    'SecurityAdvisory',
    _keys<String>(
      '',
      (db, after, n) => db.securityAdvisories
          .where((r) => r.advisoryId.greaterThanValue(after))
          .orderBy((r) => [(r.advisoryId, Order.ascending)])
          .limit(n)
          .select((r) => (r.advisoryId,))
          .fetch(),
      (id) => id,
      (id) => root.append(SecurityAdvisory, id: id),
    ),
  );

  // NOTE: Keep this around until the ModerationCase Datastore entities are gone.
  await _deleteKind<ModerationCase>(
    'ModerationCase',
    _keys<String>(
      '',
      (db, after, n) => db.moderationCases
          .where((r) => r.caseId.greaterThanValue(after))
          .orderBy((r) => [(r.caseId, Order.ascending)])
          .limit(n)
          .select((r) => (r.caseId,))
          .fetch(),
      (id) => id,
      (id) => root.append(ModerationCase, id: id),
    ),
  );

  await _deleteKind<User>(
    'User',
    _keys<String>(
      '',
      (db, after, n) => db.users
          .where((r) => r.userId.greaterThanValue(after))
          .orderBy((r) => [(r.userId, Order.ascending)])
          .limit(n)
          .select((r) => (r.userId,))
          .fetch(),
      (id) => id,
      (id) => root.append(User, id: id),
    ),
  );

  await _deleteKind<OAuthUserID>(
    'OAuthUserID',
    _keys<String>(
      '',
      (db, after, n) => db.users
          .where((r) => r.oauthUserId.asNotNull().greaterThanValue(after))
          .orderBy((r) => [(r.oauthUserId.asNotNull(), Order.ascending)])
          .limit(n)
          .select((r) => (r.oauthUserId.asNotNull(),))
          .fetch(),
      (id) => id,
      (id) => root.append(OAuthUserID, id: id),
    ),
  );

  await _deleteKind<PublisherMember>(
    'PublisherMember',
    _keys<(String, String)>(
      ('', ''),
      (db, a, n) => db.publisherMembers
          .where(
            (m) =>
                (m.publisherId > toExpr(a.$1)) |
                (m.publisherId.equalsValue(a.$1).asNotNull() &
                    (m.userId > toExpr(a.$2))),
          )
          .orderBy(
            (m) => [
              (m.publisherId, Order.ascending),
              (m.userId, Order.ascending),
            ],
          )
          .limit(n)
          .select((m) => (m.publisherId, m.userId))
          .fetch(),
      (r) => r,
      (r) => root.append(Publisher, id: r.$1).append(PublisherMember, id: r.$2),
    ),
  );

  await _deleteKind<Publisher>(
    'Publisher',
    _keys<String>(
      '',
      (db, after, n) => db.publishers
          .where((r) => r.publisherId.greaterThanValue(after))
          .orderBy((r) => [(r.publisherId, Order.ascending)])
          .limit(n)
          .select((r) => (r.publisherId,))
          .fetch(),
      (id) => id,
      (id) => root.append(Publisher, id: id),
    ),
  );

  await _deleteKind<PackageVersion>(
    'PackageVersion',
    _keys<(String, String)>(
      ('', ''),
      (db, a, n) => db.packageVersions
          .where(
            (v) =>
                (v.package > toExpr(a.$1)) |
                (v.package.equalsValue(a.$1).asNotNull() &
                    (v.version > toExpr(a.$2))),
          )
          .orderBy(
            (v) => [(v.package, Order.ascending), (v.version, Order.ascending)],
          )
          .limit(n)
          .select((v) => (v.package, v.version))
          .fetch(),
      (r) => r,
      (r) => root.append(Package, id: r.$1).append(PackageVersion, id: r.$2),
    ),
  );

  await _deleteKind<Package>(
    'Package',
    _keys<String>(
      '',
      (db, after, n) => db.packages
          .where((r) => r.name.greaterThanValue(after))
          .orderBy((r) => [(r.name, Order.ascending)])
          .limit(n)
          .select((r) => (r.name,))
          .fetch(),
      (name) => name,
      (name) => root.append(Package, id: name),
    ),
  );

  // The largest kind goes last, so that the smaller ones are finished first
  // if the task is interrupted or times out.
  await _deleteKind<PackageVersionAsset>(
    'PackageVersionAsset',
    _keys<(String, String, String)>(
      ('', '', ''),
      (db, a, n) => db.packageVersionAssets
          .where(
            (r) =>
                (r.package > toExpr(a.$1)) |
                ((r.package.equalsValue(a.$1).asNotNull()) &
                    ((r.version > toExpr(a.$2)) |
                        ((r.version.equalsValue(a.$2).asNotNull()) &
                            (r.kind > toExpr(a.$3))))),
          )
          .orderBy(
            (r) => [
              (r.package, Order.ascending),
              (r.version, Order.ascending),
              (r.kind, Order.ascending),
            ],
          )
          .limit(n)
          .select((r) => (r.package, r.version, r.kind))
          .fetch(),
      (r) => r,
      (r) => root.append(
        PackageVersionAsset,
        id: QualifiedVersionKey(package: r.$1, version: r.$2).assetId(r.$3),
      ),
    ),
  );
}

/// Deletes the entities of kind [T]: first the [knownKeys] that were read from
/// SQL, then everything else that is still returned by the Datastore query.
Future<void> _deleteKind<T extends Model>(
  String name,
  Stream<Key> knownKeys,
) async {
  final probe = dbService.query<T>()..limit(1);
  if (await probe.run().isEmpty) {
    _logger.info('No $name entities in Datastore, skipping.');
    return;
  }

  _logger.info('Deleting $name entities from Datastore by known keys...');
  var count = 0;
  final batch = <Key>[];
  Future<void> flush() async {
    if (batch.isEmpty) return;
    // Non-transactional delete: missing keys are ignored.
    await dbService.commit(deletes: List.of(batch));
    count += batch.length;
    batch.clear();
  }

  await for (final key in knownKeys) {
    batch.add(key);
    if (batch.length >= 100) {
      await flush();
    }
  }
  await flush();
  _logger.info('Deleted $count $name keys.');

  _logger.info('Deleting remaining $name entities from Datastore...');
  await dbService.deleteWithQuery<T>(dbService.query<T>());
}

/// Streams the Datastore keys for the rows returned by the paginated [fetch].
Stream<Key> _keys<C>(
  C initial,
  Future<List<C>> Function(Database<PrimarySchema> db, C after, int batchSize)
  fetch,
  C Function(C row) cursorOf,
  Key Function(C row) keyOf,
) => fetchAllPaginated<C, C>(
  initialCursor: initial,
  batchSize: 1000,
  fetchPage: fetch,
  cursorOf: cursorOf,
).map(keyOf);
