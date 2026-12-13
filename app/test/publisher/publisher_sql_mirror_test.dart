// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:clock/clock.dart';
import 'package:pub_dev/database/database.dart';
import 'package:pub_dev/database/schema.dart';
import 'package:pub_dev/package/backend.dart';
import 'package:pub_dev/publisher/backend.dart';
import 'package:pub_dev/publisher/models.dart';
import 'package:pub_dev/shared/datastore.dart';
import 'package:test/test.dart';
import 'package:typed_sql/typed_sql.dart';

import '../database/publisher_sql_utils.dart';
import '../shared/test_services.dart';

void main() {
  group('Publisher SQL mirror', () {
    Future<PublisherRow> readRow() async {
      final row = await primaryDatabase.withRetry(
        (db) => db.publishers.byKey('example.com').fetch(),
      );
      return row!;
    }

    testWithProfile(
      'skips the write when SQL is newer than Datastore',
      fn: () async {
        await publisherBackend.mirrorPublisherToSql('example.com');
        final before = await readRow();
        final newer = before.updatedAt.add(const Duration(minutes: 1));
        await primaryDatabase.transactWithRetry((db) async {
          await db.publishers
              .byKey('example.com')
              .update(
                (_, set) => set(
                  description: 'sql-newer'.asExpr,
                  updatedAt: newer.asExpr,
                ),
              )
              .execute();
        });

        await publisherBackend.mirrorPublisherToSql('example.com');

        final after = await readRow();
        expect(after.description, 'sql-newer');
        expect(after.updatedAt.isAtSameMomentAs(newer), isTrue);
      },
    );

    testWithProfile(
      'skips the write when updated and members are the same',
      fn: () async {
        await publisherBackend.mirrorPublisherToSql('example.com');
        await primaryDatabase.transactWithRetry((db) async {
          await db.publishers
              .byKey('example.com')
              .update((_, set) => set(description: 'sql-marker'.asExpr))
              .execute();
        });

        await publisherBackend.mirrorPublisherToSql('example.com');

        expect((await readRow()).description, 'sql-marker');
      },
    );

    testWithProfile(
      'writes when updated is the same but the members differ',
      fn: () async {
        await publisherBackend.mirrorPublisherToSql('example.com');
        await primaryDatabase.transactWithRetry((db) async {
          await db.publishers
              .byKey('example.com')
              .update((_, set) => set(description: 'sql-marker'.asExpr))
              .execute();
          await db.publisherMembers
              .where((m) => m.publisherId.equalsValue('example.com'))
              .delete()
              .execute();
        });

        await publisherBackend.mirrorPublisherToSql('example.com');

        await expectPublisherInSqlMatchesDatastore('example.com');
      },
    );

    testWithProfile(
      'writes when Datastore is newer than SQL',
      fn: () async {
        await publisherBackend.mirrorPublisherToSql('example.com');
        final before = await readRow();
        await primaryDatabase.transactWithRetry((db) async {
          await db.publishers
              .byKey('example.com')
              .update(
                (_, set) => set(
                  description: 'sql-older'.asExpr,
                  updatedAt: before.updatedAt
                      .subtract(const Duration(minutes: 1))
                      .asExpr,
                ),
              )
              .execute();
        });

        await publisherBackend.mirrorPublisherToSql('example.com');

        await expectPublisherInSqlMatchesDatastore('example.com');
      },
    );
  });

  group('Publisher SQL-first writes', () {
    testWithProfile(
      'SQL changes are copied to Datastore',
      fn: () async {
        await publisherBackend.mirrorPublisherToSql('example.com');
        await primaryDatabase.transactWithRetry((db) async {
          await db.publishers
              .byKey('example.com')
              .update(
                (_, set) => set(
                  description: 'sql-first'.asExpr,
                  updatedAt: clock
                      .now()
                      .toUtc()
                      .add(const Duration(minutes: 1))
                      .asExpr,
                ),
              )
              .execute();
        });

        await publisherBackend.mirrorPublisherToDatastore('example.com');

        await expectPublisherInSqlMatchesDatastore('example.com');
        final p = await dbService.lookupValue<Publisher>(
          dbService.emptyKey.append(Publisher, id: 'example.com'),
        );
        expect(p.description, 'sql-first');
      },
    );

    testWithProfile(
      'stale SQL snapshot does not regress a newer Datastore entity',
      fn: () async {
        await publisherBackend.mirrorPublisherToSql('example.com');
        final key = dbService.emptyKey.append(Publisher, id: 'example.com');
        final newer = clock.now().toUtc().add(const Duration(minutes: 1));
        final entity = await dbService.lookupValue<Publisher>(key);
        entity.description = 'datastore-newer';
        entity.updated = newer;
        await dbService.commit(inserts: [entity]);

        await publisherBackend.mirrorPublisherToDatastore('example.com');

        final p = await dbService.lookupValue<Publisher>(key);
        expect(p.description, 'datastore-newer');
        expect(p.updated, newer);
      },
    );

    testWithProfile(
      'SQL removal is copied to Datastore',
      fn: () async {
        await publisherBackend.mirrorPublisherToSql('example.com');
        // the packages of the publisher lose their owner on deletion
        for (final name in await packageBackend.packageNamesOfPublisher(
          'example.com',
        )) {
          await primaryDatabase.transactWithRetry(serializable: true, (
            db,
          ) async {
            final row = (await db.packages.byKey(name).fetch())!;
            await packageBackend.updatePackageInTx(
              db,
              row,
              isDiscontinued: true,
            );
          });
        }
        await publisherBackend.deletePublisher('example.com');

        await expectPublisherInSqlMatchesDatastore('example.com');
        expect(
          await dbService.lookupOrNull<Publisher>(
            dbService.emptyKey.append(Publisher, id: 'example.com'),
          ),
          isNull,
        );
      },
    );

    testWithProfile(
      'newer Datastore state is imported before the SQL write',
      fn: () async {
        final key = dbService.emptyKey.append(Publisher, id: 'example.com');
        final p = await dbService.lookupValue<Publisher>(key);
        p
          ..description = 'from-datastore'
          ..updated = p.updated!.add(const Duration(milliseconds: 1));
        await dbService.commit(inserts: [p]);

        await publisherBackend.setPublisherModerated(
          'example.com',
          isModerated: true,
        );

        final row = await primaryDatabase.withRetry(
          (db) => db.publishers.byKey('example.com').fetch(),
        );
        expect(row!.description, 'from-datastore');
        expect(row.isModerated, isTrue);
        await expectPublisherInSqlMatchesDatastore('example.com');
      },
    );

    testWithProfile(
      'SQL-only publisher is not removed by the mirror',
      fn: () async {
        // a missing Datastore copy must not remove the SQL row.
        await primaryDatabase.transactWithRetry((db) async {
          await db.publishers
              .insertValue(
                publisherId: 'sql-only.com',
                description: '',
                websiteUrl: 'https://sql-only.com/',
                contactEmail: null,
                createdAt: clock.now().toUtc(),
                updatedAt: clock.now().toUtc(),
                isAbandoned: true,
                isModerated: false,
                moderatedAt: null,
              )
              .execute();
        });

        await publisherBackend.mirrorPublisherToSql('sql-only.com');
        expect(
          await primaryDatabase.withRetry(
            (db) => db.publishers.byKey('sql-only.com').fetch(),
          ),
          isNotNull,
        );

        await publisherBackend.syncPublishersToDatastore();
        await expectPublisherInSqlMatchesDatastore('sql-only.com');
      },
    );
  });
}
