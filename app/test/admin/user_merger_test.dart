// Copyright (c) 2019, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:clock/clock.dart';
import 'package:pub_dev/account/backend.dart';
import 'package:pub_dev/account/like_backend.dart';
import 'package:pub_dev/admin/tools/user_merger.dart';
import 'package:pub_dev/audit/backend.dart';
import 'package:pub_dev/database/database.dart';
import 'package:pub_dev/database/schema.dart';
import 'package:pub_dev/fake/backend/fake_auth_provider.dart';
import 'package:pub_dev/package/backend.dart';
import 'package:pub_dev/publisher/backend.dart';
import 'package:pub_dev/tool/test_profile/models.dart';
import 'package:test/test.dart';
import 'package:typed_sql/typed_sql.dart';
import 'package:ulid/ulid.dart';

import '../database/package_sql_utils.dart';
import '../database/publisher_sql_utils.dart';
import '../shared/test_services.dart';

void main() {
  Future<void> _mergeAdminIntoUser() async {
    final admin = await accountBackend.lookupUserByEmail('admin@pub.dev');
    final user = await accountBackend.lookupUserByEmail('user@pub.dev');
    final merger = UserMerger(concurrency: 2);
    await merger.mergeUser(admin.userId, user.userId);
  }

  testWithProfile(
    'packages and versions',
    fn: () async {
      final admin = await accountBackend.lookupUserByEmail('admin@pub.dev');
      final user = await accountBackend.lookupUserByEmail('user@pub.dev');
      final pkg1 = (await packageBackend.lookupPackage('oxygen'))!;
      expect(pkg1.uploaders, [admin.userId]);

      await _mergeAdminIntoUser();

      final pkg = (await packageBackend.lookupPackage('oxygen'))!;
      expect(pkg.uploaders, [user.userId]);

      final pv = (await packageBackend.lookupPackageVersion(
        pkg.name!,
        pkg.latestVersion!,
      ))!;
      expect(pv.uploader, user.userId);
      await expectPackageInSqlMatchesDatastore('oxygen');
    },
  );

  testWithProfile(
    'session',
    fn: () async {
      final admin = await accountBackend.lookupUserByEmail('admin@pub.dev');
      final user = await accountBackend.lookupUserByEmail('user@pub.dev');
      final control = await withFakeAuthRequestContext(
        'control@pub.dev',
        () => requireAuthenticatedWebUser(),
      );
      await accountBackend.writeUserSessionToSql(
        sessionId: 'target',
        userId: admin.userId,
        email: admin.email,
        created: clock.now(),
        expires: clock.now(),
      );
      await accountBackend.writeUserSessionToSql(
        sessionId: 'control',
        userId: control.userId,
        email: control.userId,
        created: clock.now(),
        expires: clock.now(),
      );

      await _mergeAdminIntoUser();

      final target = await primaryDatabase.withRetry(
        (db) => db.userSessions.byKey('target').fetch(),
      );
      final controlRow = await primaryDatabase.withRetry(
        (db) => db.userSessions.byKey('control').fetch(),
      );
      expect(target!.userId, user.userId);
      expect(controlRow!.userId, control.userId);
    },
  );

  testWithProfile(
    'new consent',
    fn: () async {
      final admin = await accountBackend.lookupUserByEmail('admin@pub.dev');
      final user = await accountBackend.lookupUserByEmail('user@pub.dev');
      final control = await withFakeAuthRequestContext(
        'control@pub.dev',
        () => requireAuthenticatedWebUser(),
      );

      Future<String> insertConsent(
        String email,
        String kind,
        String from,
      ) async {
        final id = Ulid().toString();
        final created = clock.now().toUtc();
        await primaryDatabase.withRetry(
          (db) => db.consents
              .insertValue(
                id: id,
                email: email,
                dedupId: 'dedup-$id',
                kind: kind,
                argsJson: JsonValue([kind]),
                fromAgent: from,
                createdAt: created,
                expiresAt: created.add(Duration(days: 7)),
                lastNotifiedAt: null,
                notificationCount: 0,
              )
              .execute(),
        );
        return id;
      }

      final target1 = await insertConsent(admin.email!, 'k1', user.userId);
      final target2 = await insertConsent(user.email!, 'k2', admin.userId);
      final controlConsent = await insertConsent(
        control.email!,
        'k3',
        control.userId,
      );

      await _mergeAdminIntoUser();

      final list = await primaryDatabase.withRetry((db) => db.consents.fetch());
      final updated1 = list.firstWhere((c) => c.id == target1);
      final updated2 = list.firstWhere((c) => c.id == target2);
      final updated3 = list.firstWhere((c) => c.id == controlConsent);

      expect(updated1.fromAgent, user.userId);
      expect(updated2.fromAgent, user.userId);
      expect(updated3.fromAgent, control.userId);
    },
  );

  testWithProfile(
    'publisher membership',
    testProfile: TestProfile(
      publishers: [
        TestPublisher(
          name: 'example.com',
          members: [TestMember(email: 'admin@pub.dev', role: 'admin')],
        ),
        TestPublisher(
          name: 'verified.com',
          members: [TestMember(email: 'control@pub.dev', role: 'admin')],
        ),
      ],
      users: [TestUser(email: 'user@pub.dev', likes: [])],
    ),
    fn: () async {
      await _mergeAdminIntoUser();

      expect(await publisherBackend.getAdminMemberEmails('example.com'), [
        'user@pub.dev',
      ]);
      expect(await publisherBackend.getAdminMemberEmails('verified.com'), [
        'control@pub.dev',
      ]);
      await expectPublisherInSqlMatchesDatastore('example.com');
      await expectPublisherInSqlMatchesDatastore('verified.com');
    },
  );

  testWithProfile(
    'like',
    fn: () async {
      final user = await accountBackend.lookupUserByEmail('user@pub.dev');
      final admin = await accountBackend.lookupUserByEmail('admin@pub.dev');
      await likeBackend.likePackage(admin.userId, 'oxygen');
      expect(
        (await likeBackend.listPackageLikes(
          admin.userId,
        )).map((e) => e.package).toList(),
        ['oxygen'],
      );
      expect(await likeBackend.listPackageLikes(user.userId), isEmpty);

      await _mergeAdminIntoUser();

      expect(await likeBackend.listPackageLikes(admin.userId), isEmpty);
      expect(
        (await likeBackend.listPackageLikes(
          user.userId,
        )).map((e) => e.package).toList(),
        ['oxygen'],
      );
    },
  );

  testWithProfile(
    'like when the target user already likes the package',
    fn: () async {
      final user = await accountBackend.lookupUserByEmail('user@pub.dev');
      final admin = await accountBackend.lookupUserByEmail('admin@pub.dev');
      await likeBackend.likePackage(user.userId, 'oxygen');
      await likeBackend.likePackage(admin.userId, 'oxygen');
      expect((await packageBackend.lookupLikesCount('oxygen')), 2);

      await _mergeAdminIntoUser();

      expect(await likeBackend.listPackageLikes(admin.userId), isEmpty);
      expect(
        (await likeBackend.listPackageLikes(
          user.userId,
        )).map((e) => e.package).toList(),
        ['oxygen'],
      );
      expect((await packageBackend.lookupLikesCount('oxygen')), 1);
    },
  );

  testWithProfile(
    'package tombstone',
    fn: () async {
      final user = await accountBackend.lookupUserByEmail('user@pub.dev');
      final admin = await accountBackend.lookupUserByEmail('admin@pub.dev');
      await packageBackend.insertPackageTombstone(
        name: 'removed_pkg',
        moderatedAt: DateTime(2026, 1, 1),
        publisherId: null,
        uploaders: [admin.userId, user.userId],
        versions: ['1.0.0'],
      );
      await packageBackend.insertPackageTombstone(
        name: 'removed_pkg2',
        moderatedAt: DateTime(2026, 1, 1),
        publisherId: null,
        uploaders: [admin.userId],
        versions: ['1.0.0'],
      );

      await _mergeAdminIntoUser();

      final t1 = await packageBackend.lookupPackageTombstone('removed_pkg');
      expect(t1!.uploaders, [user.userId]);
      final t2 = await packageBackend.lookupPackageTombstone('removed_pkg2');
      expect(t2!.uploaders, [user.userId]);
    },
  );

  testWithProfile(
    'audit log record',
    fn: () async {
      final user = await accountBackend.lookupUserByEmail('user@pub.dev');
      final admin = await accountBackend.lookupUserByEmail('admin@pub.dev');
      await _mergeAdminIntoUser();
      final adminRecords = await auditBackend.listRecordsForUserId(
        admin.userId,
      );
      expect(adminRecords.records, isEmpty);
      final userRecords = await auditBackend.listRecordsForUserId(user.userId);
      expect(userRecords.records, isNotEmpty);
    },
  );
}
