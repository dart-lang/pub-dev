// Copyright (c) 2019, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:clock/clock.dart';
import 'package:gcloud/db.dart';
import 'package:pub_dev/account/backend.dart';
import 'package:pub_dev/account/consent_backend.dart';
import 'package:pub_dev/account/like_backend.dart';
import 'package:pub_dev/account/models.dart';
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

import '../database/like_sql_utils.dart';
import '../database/package_sql_utils.dart';
import '../database/publisher_sql_utils.dart';
import '../shared/test_services.dart';

void main() {
  Future<void> _corruptAndFix() async {
    // Using Datastore entities, as the SQL mirror may be missing on purpose.
    final users = await dbService.query<User>().run().toList();
    final admin = users.singleWhere((u) => u.email == 'admin@pub.dev');
    final user = users.singleWhere((u) => u.email == 'user@pub.dev');
    await dbService.withTransaction((tx) async {
      final oauth = await tx.lookupValue<OAuthUserID>(
        dbService.emptyKey.append(OAuthUserID, id: admin.oauthUserId),
      );
      final u = await tx.lookupValue<User>(
        dbService.emptyKey.append(User, id: admin.userId),
      );
      u.oauthUserId = user.oauthUserId;
      tx.queueMutations(inserts: [u], deletes: [oauth.key]);
      await tx.commit();
    });
    final merger = UserMerger(
      db: dbService,
      concurrency: 2,
      omitEmailCheck: true,
    );
    await merger.fixAll();
  }

  testWithProfile(
    'packages and versions',
    fn: () async {
      final admin = await accountBackend.lookupUserByEmail('admin@pub.dev');
      final user = await accountBackend.lookupUserByEmail('user@pub.dev');
      final pkg1 = (await packageBackend.lookupPackage('oxygen'))!;
      expect(pkg1.uploaders, [admin.userId]);

      await _corruptAndFix();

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
    'packages and versions when the target user is missing from SQL',
    fn: () async {
      final user = await accountBackend.lookupUserByEmail('user@pub.dev');
      await primaryDatabase.withRetry(
        (db) => db.users.delete(user.userId).execute(),
      );

      await _corruptAndFix();

      final pkg = (await packageBackend.lookupPackage('oxygen'))!;
      expect(pkg.uploaders, [user.userId]);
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

      await _corruptAndFix();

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

      final target1 = Consent.init(
        email: admin.email,
        kind: 'k1',
        args: ['1'],
        fromAgent: user.userId,
      );
      final target2 = Consent.init(
        email: user.email,
        kind: 'k2',
        args: ['2'],
        fromAgent: admin.userId,
      );
      final controlConsent = Consent.init(
        email: control.email,
        kind: 'k3',
        args: ['3'],
        fromAgent: control.userId,
      );
      await dbService.commit(inserts: [target1, target2, controlConsent]);

      await _corruptAndFix();
      // the merge migrates only the affected entities
      await consentBackend.migrateFromDatastore(minAge: Duration.zero);

      final list = await primaryDatabase.withRetry((db) => db.consents.fetch());
      final updated1 = list.firstWhere((c) => c.id == target1.id);
      final updated2 = list.firstWhere((c) => c.id == target2.id);
      final updated3 = list.firstWhere((c) => c.id == controlConsent.id);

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
      await _corruptAndFix();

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

      await _corruptAndFix();

      expect(await likeBackend.listPackageLikes(admin.userId), isEmpty);
      expect(
        (await likeBackend.listPackageLikes(
          user.userId,
        )).map((e) => e.package).toList(),
        ['oxygen'],
      );
      await expectLikesInSqlMatchDatastore();
    },
  );

  testWithProfile(
    'like when the target user already likes the package',
    fn: () async {
      final user = await accountBackend.lookupUserByEmail('user@pub.dev');
      final admin = await accountBackend.lookupUserByEmail('admin@pub.dev');
      await likeBackend.likePackage(user.userId, 'oxygen');
      await likeBackend.likePackage(admin.userId, 'oxygen');
      expect((await packageBackend.lookupPackage('oxygen'))!.likes, 2);

      await _corruptAndFix();

      expect(await likeBackend.listPackageLikes(admin.userId), isEmpty);
      expect(
        (await likeBackend.listPackageLikes(
          user.userId,
        )).map((e) => e.package).toList(),
        ['oxygen'],
      );
      expect((await packageBackend.lookupPackage('oxygen'))!.likes, 1);
      await expectLikesInSqlMatchDatastore();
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

      await _corruptAndFix();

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
      await _corruptAndFix();
      final adminRecords = await auditBackend.listRecordsForUserId(
        admin.userId,
      );
      expect(adminRecords.records, isEmpty);
      final userRecords = await auditBackend.listRecordsForUserId(user.userId);
      expect(userRecords.records, isNotEmpty);
    },
  );
}
