// Copyright (c) 2019, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:clock/clock.dart';
import 'package:pub_dev/account/backend.dart';
import 'package:pub_dev/account/like_backend.dart';
import 'package:pub_dev/account/models.dart';
import 'package:pub_dev/database/database.dart';
import 'package:pub_dev/database/schema.dart';
import 'package:pub_dev/fake/backend/fake_auth_provider.dart';
import 'package:pub_dev/package/backend.dart';
import 'package:pub_dev/package/models.dart';
import 'package:pub_dev/shared/datastore.dart';
import 'package:test/test.dart';
import 'package:typed_sql/typed_sql.dart';

import '../database/like_sql_utils.dart';
import '../database/package_sql_utils.dart';
import '../shared/handlers_test_utils.dart';
import '../shared/test_models.dart';
import '../shared/test_services.dart';

void main() {
  group('/api/account/likes', () {
    final pkg1 = 'oxygen';
    final pkg2 = 'neon';

    testWithProfile(
      'Like package',
      fn: () async {
        final client = await createFakeAuthPubApiClient(
          email: userAtPubDevEmail,
        );
        final rs = await client.getLikePackage(pkg1);
        expect(rs.package, pkg1);
        expect(rs.liked, false);

        final rs2 = await client.likePackage(pkg1);
        expect(rs2.package, pkg1);
        expect(rs2.liked, true);

        final rs3 = await client.getLikePackage(pkg1);
        expect(rs3.package, pkg1);
        expect(rs3.liked, true);

        await expectPackageInSqlMatchesDatastore(pkg1);
        await expectLikesInSqlMatchDatastore();
      },
    );

    testWithProfile(
      'Like already liked package',
      fn: () async {
        final client = await createFakeAuthPubApiClient(
          email: userAtPubDevEmail,
        );
        final rs = await client.likePackage(pkg1);
        expect(rs.package, pkg1);
        expect(rs.liked, true);

        final rs2 = await client.likePackage(pkg1);
        expect(rs2.package, pkg1);
        expect(rs2.liked, true);

        final rs3 = await client.getLikePackage(pkg1);
        expect(rs3.package, pkg1);
        expect(rs3.liked, true);
      },
    );

    testWithProfile(
      'Like non-existing package',
      fn: () async {
        final client = await createFakeAuthPubApiClient(
          email: userAtPubDevEmail,
        );
        await expectApiException(
          client.likePackage('non_existing_package'),
          status: 404,
        );
      },
    );

    testWithProfile(
      'List package likes',
      fn: () async {
        final client = await createFakeAuthPubApiClient(
          email: userAtPubDevEmail,
        );
        final rs = await client.listPackageLikes();
        expect(rs.likedPackages!.isEmpty, true);

        final rs2 = await client.likePackage(pkg1);
        expect(rs2.package, pkg1);
        expect(rs2.liked, true);

        final rs3 = await client.likePackage(pkg2);
        expect(rs3.package, pkg2);
        expect(rs3.liked, true);

        final rs4 = await client.listPackageLikes();
        expect(rs4.likedPackages!.length, 2);
        expect(rs4.likedPackages!.map((e) => e.package), contains(pkg1));
        expect(rs4.likedPackages!.map((e) => e.package), contains(pkg2));
        expect(rs4.likedPackages![0].liked, true);
        expect(rs4.likedPackages![1].liked, true);
      },
    );

    testWithProfile(
      'Unlike package',
      fn: () async {
        final client = await createFakeAuthPubApiClient(
          email: userAtPubDevEmail,
        );
        final rs = await client.listPackageLikes();
        expect(rs.likedPackages!.isEmpty, true);

        final rs2 = await client.likePackage(pkg1);
        expect(rs2.package, pkg1);
        expect(rs2.liked, true);

        final rs3 = await client.likePackage(pkg2);
        expect(rs3.package, pkg2);
        expect(rs3.liked, true);

        final rs4 = await client.listPackageLikes();
        expect(rs4.likedPackages!.length, 2);
        expect(rs4.likedPackages![0].liked, true);
        expect(rs4.likedPackages![1].liked, true);

        await client.unlikePackage(pkg1);

        final rs5 = await client.getLikePackage(pkg1);
        expect(rs5.package, pkg1);
        expect(rs5.liked, false);

        final rs6 = await client.listPackageLikes();
        expect(rs6.likedPackages!.length, 1);
        expect(rs6.likedPackages![0].package, pkg2);

        await expectPackageInSqlMatchesDatastore(pkg1);
        await expectPackageInSqlMatchesDatastore(pkg2);
        await expectLikesInSqlMatchDatastore();
      },
    );

    testWithProfile(
      'Like keeps the concurrent Package changes in SQL',
      fn: () async {
        // A concurrent operation committed the Package in Datastore, but its
        // SQL mirror is not applied yet.
        await withRetryTransaction(dbService, (tx) async {
          final p = await tx.lookupValue<Package>(
            dbService.emptyKey.append(Package, id: pkg1),
          );
          p.isDiscontinued = true;
          p.updated = clock.now().toUtc();
          tx.insert(p);
        });
        final stale = (await packageBackend.lookupPackage(pkg1))!;

        final client = await createFakeAuthPubApiClient(
          email: userAtPubDevEmail,
        );
        await client.likePackage(pkg1);

        // The late mirror of the older snapshot must not matter.
        await packageBackend.mirrorPackageToSql(stale);
        await expectPackageInSqlMatchesDatastore(pkg1);
        final row = await primaryDatabase.withRetry(
          (db) => db.packages.byKey(pkg1).fetch(),
        );
        expect(row!.isDiscontinued, isTrue);
        expect(row.likesCount, 1);
      },
    );

    testWithProfile(
      'Backfill restores missing like entities',
      fn: () async {
        final client = await createFakeAuthPubApiClient(
          email: userAtPubDevEmail,
        );
        await client.likePackage(pkg1);
        await client.likePackage(pkg2);
        expect(await likeBackend.backfillDatastoreFromSql(), 0);

        final user = await accountBackend.lookupUserByEmail(userAtPubDevEmail);
        final key = dbService.emptyKey
            .append(User, id: user.userId)
            .append(Like, id: pkg2);

        // restores the missing entity
        await withRetryTransaction(dbService, (tx) async => tx.delete(key));
        expect(await likeBackend.backfillDatastoreFromSql(), 1);
        await expectLikesInSqlMatchDatastore();

        // removes the entity without an SQL row
        await primaryDatabase.withRetry(
          (db) => db.packageLikes.delete(user.userId, pkg2).execute(),
        );
        expect(await likeBackend.backfillDatastoreFromSql(), 1);
        expect(await dbService.lookupOrNull<Like>(key), isNull);
        expect(await likeBackend.backfillDatastoreFromSql(), 0);
      },
    );

    testWithProfile(
      'Backfill fixes the likes count of the Package entity',
      fn: () async {
        final client = await createFakeAuthPubApiClient(
          email: userAtPubDevEmail,
        );
        await client.likePackage(pkg1);
        await withRetryTransaction(dbService, (tx) async {
          final p = await tx.lookupValue<Package>(
            dbService.emptyKey.append(Package, id: pkg1),
          );
          p.likes = 0;
          tx.insert(p);
        });
        expect(await likeBackend.backfillDatastoreFromSql(), 1);
        final p = await packageBackend.lookupPackage(pkg1);
        expect(p!.likes, 1);
        expect(await likeBackend.backfillDatastoreFromSql(), 0);
        await expectPackageInSqlMatchesDatastore(pkg1);
      },
    );

    testWithProfile(
      'Stale Datastore mirror does not overwrite the SQL likes count',
      fn: () async {
        final stale = (await packageBackend.lookupPackage(pkg1))!;
        final client = await createFakeAuthPubApiClient(
          email: userAtPubDevEmail,
        );
        await client.likePackage(pkg1);
        expect(await packageBackend.lookupLikesCount(pkg1), 1);

        // Stale snapshot (old count), but with a newer `updated`, committed
        // to Datastore.
        stale.updated = clock.now().toUtc().add(Duration(seconds: 1));
        await withRetryTransaction(dbService, (tx) async {
          tx.insert(stale);
        });
        await packageBackend.mirrorPackageToSql(stale);
        // SQL keeps its likes count, Datastore holds the stale one.
        expect(await packageBackend.lookupLikesCount(pkg1), 1);
        expect((await packageBackend.lookupPackage(pkg1))!.likes, 0);
        final updatedBefore = (await packageBackend.lookupPackage(
          pkg1,
        ))!.updated;
        expect(await likeBackend.reconcileLikesCount(pkg1), isFalse);
        // The mirror is restored from SQL, the newer `updated` stays.
        final restored = (await packageBackend.lookupPackage(pkg1))!;
        expect(restored.likes, 1);
        expect(restored.updated, updatedBefore);
      },
    );

    testWithProfile(
      'Reconcile fixes a wrong Datastore mirror from SQL',
      fn: () async {
        final client = await createFakeAuthPubApiClient(
          email: userAtPubDevEmail,
        );
        await client.likePackage(pkg1);
        await withRetryTransaction(dbService, (tx) async {
          final p = await tx.lookupValue<Package>(
            dbService.emptyKey.append(Package, id: pkg1),
          );
          p.likes = 5;
          tx.insert(p);
        });
        expect(await likeBackend.syncPackageEntity(pkg1), isTrue);
        expect((await packageBackend.lookupPackage(pkg1))!.likes, 1);
        expect(await packageBackend.lookupLikesCount(pkg1), 1);
        expect(await likeBackend.syncPackageEntity(pkg1), isFalse);
      },
    );

    testWithProfile(
      'Unlike non-existing package',
      fn: () async {
        final client = await createFakeAuthPubApiClient(
          email: userAtPubDevEmail,
        );
        await expectApiException(
          client.unlikePackage('non_existing_package'),
          status: 404,
        );
      },
    );

    testWithProfile(
      'Two users don\'t affect each other\'s package likes.',
      fn: () async {
        final client = await createFakeAuthPubApiClient(
          email: userAtPubDevEmail,
        );
        final client2 = await createFakeAuthPubApiClient(
          email: adminAtPubDevEmail,
        );
        final rs = await client.listPackageLikes();
        expect(rs.likedPackages!.isEmpty, true);

        final rs1 = await client2.listPackageLikes();
        expect(rs1.likedPackages!.isEmpty, true);

        final rs2 = await client.likePackage(pkg1);
        expect(rs2.package, pkg1);
        expect(rs2.liked, true);

        final rs3 = await client2.listPackageLikes();
        expect(rs3.likedPackages!.isEmpty, true);
      },
    );

    testWithProfile(
      'Package likes property is incremented/decremented.',
      fn: () async {
        final client = await createFakeAuthPubApiClient(
          email: userAtPubDevEmail,
        );
        final client2 = await createFakeAuthPubApiClient(
          email: adminAtPubDevEmail,
        );
        final rs = await client.getPackageLikes(pkg1);
        expect(rs.likes, 0);
        final rs2 = await client2.getPackageLikes(pkg1);
        expect(rs2.likes, 0);

        await client.likePackage(pkg1);

        final rs3 = await client.getPackageLikes(pkg1);
        expect(rs3.likes, 1);
        final rs4 = await client2.getPackageLikes(pkg1);
        expect(rs4.likes, 1);

        await client2.likePackage(pkg1);

        final rs5 = await client.getPackageLikes(pkg1);
        expect(rs5.likes, 2);
        final rs6 = await client2.getPackageLikes(pkg1);
        expect(rs6.likes, 2);

        await client.unlikePackage(pkg1);

        final rs7 = await client.getPackageLikes(pkg1);
        expect(rs7.likes, 1);
        final rs8 = await client2.getPackageLikes(pkg1);
        expect(rs8.likes, 1);

        /// Unliking already unliked package doesn't cause decrement
        await client.unlikePackage(pkg1);

        final rs9 = await client.getPackageLikes(pkg1);
        expect(rs9.likes, 1);
        final rs10 = await client2.getPackageLikes(pkg1);
        expect(rs10.likes, 1);

        await client2.unlikePackage(pkg1);

        final rs11 = await client.getPackageLikes(pkg1);
        expect(rs11.likes, 0);
        final rs12 = await client2.getPackageLikes(pkg1);
        expect(rs12.likes, 0);
      },
    );

    testWithProfile(
      'Get number of likes for non-existing package.',
      fn: () async {
        final client = await createFakeAuthPubApiClient(
          email: userAtPubDevEmail,
        );
        await expectApiException(
          client.getPackageLikes('non_existing_package'),
          status: 404,
        );
      },
    );

    testWithProfile(
      'Get number of likes for client without authorization header.',
      fn: () async {
        final client = createPubApiClient();
        final rs = await client.getPackageLikes(pkg1);
        expect(rs.likes, 0);

        final authenticatedClient = await createFakeAuthPubApiClient(
          email: userAtPubDevEmail,
        );
        await authenticatedClient.likePackage(pkg1);

        final rs1 = await client.getPackageLikes(pkg1);
        expect(rs1.likes, 1);
      },
    );
  });
}
