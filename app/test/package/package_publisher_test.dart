// Copyright (c) 2019, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';

import 'package:_pub_shared/data/package_api.dart';
import 'package:pub_dev/account/backend.dart';
import 'package:pub_dev/audit/backend.dart';
import 'package:pub_dev/database/database.dart';
import 'package:pub_dev/database/schema.dart';
import 'package:pub_dev/fake/backend/fake_auth_provider.dart';
import 'package:pub_dev/fake/backend/fake_email_sender.dart';
import 'package:pub_dev/frontend/handlers/pubapi.client.dart';
import 'package:pub_dev/package/backend.dart';
import 'package:pub_dev/publisher/backend.dart';
import 'package:pub_dev/tool/test_profile/models.dart';
import 'package:test/test.dart';
import 'package:typed_sql/typed_sql.dart';

import '../database/package_sql_utils.dart';
import '../database/publisher_sql_utils.dart';
import '../shared/handlers_test_utils.dart';
import '../shared/test_models.dart';
import '../shared/test_services.dart';
import 'backend_test_utils.dart';

void main() {
  group('Get publisher info', () {
    _testNoPackage((client) => client.getPackagePublisher('no_package'));
    _testPublisherModerated((client) => client.publisherInfo('example.com'));

    testWithProfile(
      'traditional package, not authenticated user',
      fn: () async {
        final client = createPubApiClient();
        final rs = await client.getPackagePublisher('oxygen');
        expect(rs.toJson(), {'publisherId': null});
      },
    );
  });

  group('Set publisher for a traditional package', () {
    _testNoPackage(
      (client) => client.setPackagePublisher(
        'no_package',
        PackagePublisherInfo(publisherId: 'no-domain.net'),
      ),
    );

    _testNoPublisher(
      (client) => client.setPackagePublisher(
        'oxygen',
        PackagePublisherInfo(publisherId: 'no-domain.net'),
      ),
    );

    _testPublisherModerated(
      (client) => client.setPackagePublisher(
        'oxygen',
        PackagePublisherInfo(publisherId: 'example.com'),
      ),
    );

    _testUserNotMemberOfPublisher(
      fn: (client) => client.setPackagePublisher(
        'oxygen',
        PackagePublisherInfo(publisherId: 'example.com'),
      ),
    );

    _testUserNotAdminOfPublisher(
      fn: (client) => client.setPackagePublisher(
        'oxygen',
        PackagePublisherInfo(publisherId: 'example.com'),
      ),
    );

    testWithProfile(
      'User is not an uploader',
      fn: () async {
        final client = await createFakeAuthPubApiClient(
          email: userAtPubDevEmail,
        );
        final rs = client.setPackagePublisher(
          'oxygen',
          PackagePublisherInfo(publisherId: 'example.com'),
        );
        await expectApiException(
          rs,
          status: 403,
          code: 'InsufficientPermissions',
        );
        expect(fakeEmailSender.sentMessages, isEmpty);
      },
    );

    testWithProfile(
      'successful',
      fn: () async {
        final client = await createFakeAuthPubApiClient(
          email: adminAtPubDevEmail,
        );
        final rs = await client.setPackagePublisher(
          'oxygen',
          PackagePublisherInfo(publisherId: 'example.com'),
        );
        expect(_json(rs.toJson()), {'publisherId': 'example.com'});

        // also making sure it is idempotent
        final rs2 = await client.setPackagePublisher(
          'oxygen',
          PackagePublisherInfo(publisherId: 'example.com'),
        );
        expect(_json(rs2.toJson()), {'publisherId': 'example.com'});

        final p = (await packageBackend.lookupPackageRow('oxygen'))!;
        expect(p.publisherId, 'example.com');
        expect((await packageUploaders(p.name)), []);

        final info = await client.getPackagePublisher('oxygen');
        expect(_json(info.toJson()), _json(rs.toJson()));

        final auditLogs = await auditBackend.listRecordsForPublisher(
          'example.com',
        );
        expect(
          auditLogs.records.map((e) => e.summary),
          contains(
            'Package `oxygen` was transferred to publisher `example.com` by `admin@pub.dev`.',
          ),
        );
        expect(fakeEmailSender.sentMessages, hasLength(1));
        final email = fakeEmailSender.sentMessages.single;
        expect(email.subject, contains('transferred'));
        expect(email.subject, contains('example.com'));
        expect(email.bodyText, contains('support@'));
        expect(email.bodyText, contains('/packages/oxygen'));
        expect(email.recipients.map((e) => e.email).toList(), [
          'admin@pub.dev',
        ]);
      },
    );
  });

  group('Upload with a publisher', () {
    testWithProfile(
      'not an admin',
      fn: () async {
        final client = await createFakeAuthPubApiClient(
          email: adminAtPubDevEmail,
        );
        await client.setPackagePublisher(
          'oxygen',
          PackagePublisherInfo(publisherId: 'example.com'),
        );
        final tarball = await packageArchiveBytes(
          pubspecContent: generatePubspecYaml('oxygen', '3.0.0'),
        );
        final rs = createPubApiClient(
          authToken: userClientToken,
        ).uploadPackageBytes(tarball);
        await expectApiException(
          rs,
          status: 403,
          code: 'InsufficientPermissions',
        );
      },
    );

    testWithProfile(
      'successful',
      fn: () async {
        final client = await createFakeAuthPubApiClient(
          email: adminAtPubDevEmail,
        );
        await client.setPackagePublisher(
          'oxygen',
          PackagePublisherInfo(publisherId: 'example.com'),
        );
        final tarball = await packageArchiveBytes(
          pubspecContent: generatePubspecYaml('oxygen', '3.0.0'),
        );
        final message = await createPubApiClient(
          authToken: adminClientToken,
        ).uploadPackageBytes(tarball);
        expect(message.success.message, contains('Successfully uploaded'));
        expect(message.success.message, contains('3.0.0'));
      },
    );
  });

  group('Move between publishers', () {
    TestProfile _profile() => TestProfile(
      generatedPackages: [
        GeneratedTestPackage(name: 'one', publisher: 'verified.com'),
        GeneratedTestPackage(name: 'two', publisher: 'example.com'),
      ],
      defaultUser: 'admin@pub.dev',
    );

    _testNoPackage((client) async {
      return client.setPackagePublisher(
        'no_package',
        PackagePublisherInfo(publisherId: 'no-domain.net'),
      );
    });

    _testNoPublisher((client) async {
      return client.setPackagePublisher(
        'one',
        PackagePublisherInfo(publisherId: 'no-domain.net'),
      );
    });

    _testPublisherModerated(
      (client) => client.setPackagePublisher(
        'one',
        PackagePublisherInfo(publisherId: 'example.com'),
      ),
      testProfile: _profile(),
      publisherId: 'example.com',
    );

    _testPublisherModerated(
      (client) => client.setPackagePublisher(
        'one',
        PackagePublisherInfo(publisherId: 'example.com'),
      ),
      testProfile: _profile(),
      publisherId: 'verified.com',
      status: 403,
      code: 'InsufficientPermissions',
    );

    _testNoActiveUser((client) async {
      return client.setPackagePublisher(
        'one',
        PackagePublisherInfo(publisherId: 'example.com'),
      );
    });

    _testUserNotMemberOfPublisher(
      testProfile: _profile(),
      fn: (client) async => client.setPackagePublisher(
        'one',
        PackagePublisherInfo(publisherId: 'example.com'),
      ),
    );

    _testUserNotAdminOfPublisher(
      testProfile: _profile(),
      fn: (client) async => client.setPackagePublisher(
        'one',
        PackagePublisherInfo(publisherId: 'example.com'),
      ),
    );

    testWithProfile(
      'successful',
      testProfile: _profile(),
      fn: () async {
        final client = await createFakeAuthPubApiClient(
          email: adminAtPubDevEmail,
        );
        final rs = await client.setPackagePublisher(
          'one',
          PackagePublisherInfo(publisherId: 'example.com'),
        );
        expect(_json(rs.toJson()), {'publisherId': 'example.com'});

        final p = (await packageBackend.lookupPackageRow('one'))!;
        expect(p.publisherId, 'example.com');
        expect((await packageUploaders(p.name)), []);

        final info = await client.getPackagePublisher('one');
        expect(_json(info.toJson()), _json(rs.toJson()));

        expect(fakeEmailSender.sentMessages, hasLength(1));
        final email = fakeEmailSender.sentMessages.single;
        expect(email.subject, contains('transferred'));
        expect(email.subject, contains('example.com'));
        expect(email.bodyText, contains('verified.com'));
        expect(email.bodyText, contains('example.com'));
        expect(email.bodyText, contains('support@'));
        expect(email.bodyText, contains('/packages/one'));
        expect(email.recipients.map((e) => e.email).toList(), [
          'admin@pub.dev',
        ]);
      },
    );
  });
}

dynamic _json(Object? value) => json.decode(json.encode(value));

void _testUserNotMemberOfPublisher({
  required Future<void> Function(PubApiClient client) fn,
  String? email,
  TestProfile? testProfile,
}) {
  email ??= 'other@pub.dev';
  testWithProfile(
    'Active user is not a member of publisher',
    testProfile: testProfile,
    fn: () async {
      final client = await createFakeAuthPubApiClient(email: email!);
      final rs = fn(client);
      await expectApiException(
        rs,
        status: 403,
        code: 'InsufficientPermissions',
      );
    },
  );
}

void _testUserNotAdminOfPublisher({
  required Future<void> Function(PubApiClient client) fn,
  String? email,
  TestProfile? testProfile,
}) {
  email ??= adminAtPubDevEmail;
  testWithProfile(
    'Active user is not admin of publisher',
    testProfile: testProfile,
    fn: () async {
      await withFakeAuthRequestContext(email!, () async {
        final user = await requireAuthenticatedWebUser();
        final members = await primaryDatabase.withRetry(
          (db) => db.publisherMembers
              .where(
                (m) =>
                    m.publisherId.equalsValue('example.com') &
                    m.userId.equalsValue(user.userId),
              )
              .fetch(),
        );
        expect(members, isNotEmpty);
        await setPublisherMemberRole('example.com', user.userId, 'non-admin');
      });
      final client = await createFakeAuthPubApiClient(email: email!);
      final rs = fn(client);
      await expectApiException(
        rs,
        status: 403,
        code: 'InsufficientPermissions',
      );
    },
  );
}

void _testNoActiveUser(Future Function(PubApiClient client) fn) {
  testWithProfile(
    'No active user',
    fn: () async {
      final client = createPubApiClient();
      final rs = fn(client);
      await expectApiException(
        rs,
        status: 401,
        code: 'MissingAuthentication',
        message: 'Authentication failed',
      );
    },
  );
}

void _testNoPackage(Future Function(PubApiClient client) fn) {
  testWithProfile(
    'No package with given name',
    fn: () async {
      final client = await createFakeAuthPubApiClient(
        email: adminAtPubDevEmail,
      );
      final rs = fn(client);
      await expectApiException(rs, status: 404, code: 'NotFound');
    },
  );
}

void _testNoPublisher(Future Function(PubApiClient client) fn) {
  testWithProfile(
    'No publisher with given id',
    fn: () async {
      final client = await createFakeAuthPubApiClient(
        email: adminAtPubDevEmail,
      );
      final rs = fn(client);
      await expectApiException(rs, status: 404, code: 'NotFound');
    },
  );
}

void _testPublisherModerated(
  Future Function(PubApiClient client) fn, {
  String publisherId = 'example.com',
  TestProfile? testProfile,
  int status = 404,
  String code = 'NotFound',
}) {
  testWithProfile(
    'Publisher $publisherId is moderated',
    testProfile: testProfile,
    fn: () async {
      await publisherBackend.setPublisherModerated(
        publisherId,
        isModerated: true,
      );

      final client = await createFakeAuthPubApiClient(
        email: adminAtPubDevEmail,
      );
      final rs = fn(client);
      await expectApiException(rs, status: status, code: code);
    },
  );
}
