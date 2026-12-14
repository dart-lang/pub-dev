// Copyright (c) 2020, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:pub_dev/account/like_backend.dart';
import 'package:pub_dev/database/database.dart';
import 'package:pub_dev/database/schema.dart';
import 'package:pub_dev/package/backend.dart';
import 'package:pub_dev/tool/test_profile/models.dart';
import 'package:test/test.dart';
import 'package:typed_sql/typed_sql.dart';

import '../../shared/test_services.dart';

void main() {
  group('pub.dev importer tests', () {
    testWithProfile(
      'retry',
      testProfile: TestProfile(
        defaultUser: 'dev@example.com',
        importedPackages: [
          TestPackage(
            name: 'retry',
            versions: [TestVersion(version: '3.1.0')],
            publisher: 'example.com',
          ),
        ],
      ),
      fn: () async {
        final users = await primaryDatabase.withRetry((db) => db.users.fetch());
        expect(users.single.userId, hasLength(36));
        expect(users.single.oauthUserId, 'dev-example-com');

        final packages = await packageBackend.allPackages().toList();
        expect(packages.single.name, 'retry');
        expect(packages.single.publisherId, 'example.com');
        expect(packages.single.latestVersion, '3.1.0');

        final versions = await packageBackend.allPackageVersions().toList();
        expect(versions.single.version, '3.1.0');
        expect(versions.single.uploader, users.single.userId);

        final publishers = await primaryDatabase.withRetry(
          (db) => db.publishers.fetch(),
        );
        expect(publishers.single.publisherId, 'example.com');

        final members = await primaryDatabase.withRetry(
          (db) => db.publisherMembers.fetch(),
        );
        expect(members.single.userId, users.single.userId);
        expect(members.single.role, 'admin');
      },
    );

    testWithProfile(
      'http',
      testProfile: TestProfile(
        importedPackages: [
          TestPackage(name: 'http', uploaders: ['dev@example.com']),
        ],
      ),
      fn: () async {
        final users = await primaryDatabase.withRetry((db) => db.users.fetch());
        expect(users.single.userId, hasLength(36));
        expect(users.single.oauthUserId, 'dev-example-com');

        final packages = await packageBackend.allPackages().toList();
        final packageNames = packages.map((p) => p.name).toSet();
        expect(packageNames, contains('http'));
        expect(packageNames, contains('http_parser'));
        expect(packageNames, contains('path'));

        final publishers = await primaryDatabase.withRetry(
          (db) => db.publishers.fetch(),
        );
        expect(publishers, isEmpty);

        final members = await primaryDatabase.withRetry(
          (db) => db.publisherMembers.fetch(),
        );
        expect(members, isEmpty);
      },
    );
  });

  group('semi-random importer tests', () {
    testWithProfile(
      'sample',
      testProfile: TestProfile(
        defaultUser: 'dev@example.com',
        generatedPackages: [GeneratedTestPackage(name: 'sample')],
      ),
      fn: () async {
        final users = await primaryDatabase.withRetry((db) => db.users.fetch());
        expect(users.single.userId, hasLength(36));
        expect(users.single.oauthUserId, 'dev-example-com');

        final packages = await packageBackend.allPackages().toList();
        expect(packages.single.name, 'sample');
        expect(packages.single.publisherId, isNull);
        expect(packages.single.latestVersion, '1.2.7');

        final versions = await packageBackend.allPackageVersions().toList();
        expect(versions.single.version, '1.2.7');
        expect(versions.single.uploader, users.single.userId);

        final publishers = await primaryDatabase.withRetry(
          (db) => db.publishers.fetch(),
        );
        expect(publishers, isEmpty);

        final members = await primaryDatabase.withRetry(
          (db) => db.publisherMembers.fetch(),
        );
        expect(members, isEmpty);
      },
    );

    testWithProfile(
      'fill in likes',
      testProfile: TestProfile(
        generatedPackages: [
          GeneratedTestPackage(name: 'sample', likeCount: 10),
        ],
        users: [
          TestUser(email: 'admin@pub.dev', likes: ['sample']),
        ],
        defaultUser: 'admin@pub.dev',
      ),
      fn: () async {
        // Has 10 likes.
        expect(await packageBackend.lookupLikesCount('sample'), 10);

        // Has 10 users.
        final users = await primaryDatabase.withRetry((db) => db.users.fetch());
        expect(users, hasLength(10));

        // All of the is liking the package.
        for (final user in users) {
          final status = await likeBackend.getPackageLikeStatus(
            user.userId,
            'sample',
          );
          expect(status, isNotNull);
        }
      },
    );
  });
}
