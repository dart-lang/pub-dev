// Copyright (c) 2021, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';

import 'package:_pub_shared/data/package_api.dart';
import 'package:pub_dev/database/database.dart';
import 'package:pub_dev/database/schema.dart';
import 'package:pub_dev/fake/backend/fake_auth_provider.dart';
import 'package:pub_dev/package/backend.dart';
import 'package:pub_dev/service/async_queue/async_queue.dart';
import 'package:pub_dev/tool/test_profile/models.dart';
import 'package:test/test.dart';
import 'package:typed_sql/typed_sql.dart';

import '../shared/handlers_test_utils.dart';
import '../shared/test_models.dart';
import '../shared/test_services.dart';
import 'backend_test_utils.dart';

void main() {
  group('Retractions', () {
    Future<void> expectVersions({
      String package = 'oxygen',
      dynamic retractable,
      dynamic recentlyRetracted,
    }) async {
      if (retractable != null) {
        final r1 = await packageBackend.listRetractableVersions(package);
        expect(r1.map((pv) => pv.version).toList(), retractable);
      }
      if (recentlyRetracted != null) {
        final u1 = await packageBackend.listRecentlyRetractedVersions('oxygen');
        expect(u1.map((pv) => pv.version).toList(), recentlyRetracted);
      }
    }

    testWithProfile(
      'unauthenticated',
      fn: () async {
        final client = createPubApiClient();
        await expectApiException(
          client.setVersionOptions('oxygen', '1.2.0', VersionOptions()),
          status: 401,
          code: 'MissingAuthentication',
        );
      },
    );

    testWithProfile(
      'unauthorized',
      fn: () async {
        final client = await createFakeAuthPubApiClient(
          email: userAtPubDevEmail,
        );
        await expectApiException(
          client.setVersionOptions('oxygen', '1.2.0', VersionOptions()),
          status: 403,
          code: 'InsufficientPermissions',
        );
      },
    );

    testWithProfile(
      'bad package',
      fn: () async {
        final client = await createFakeAuthPubApiClient(
          email: adminAtPubDevEmail,
        );
        await expectApiException(
          client.setVersionOptions('no_package', '1.2.0', VersionOptions()),
          status: 404,
          code: 'NotFound',
        );
      },
    );

    testWithProfile(
      'bad version',
      fn: () async {
        final client = await createFakeAuthPubApiClient(
          email: adminAtPubDevEmail,
        );
        await expectApiException(
          client.setVersionOptions('oxygen', '10.0.0', VersionOptions()),
          status: 404,
          code: 'NotFound',
        );
      },
    );

    testWithProfile(
      'wait too long before retraction',
      fn: () async {
        await expectVersions(
          retractable: ['1.0.0', '1.2.0', '2.0.0-dev'],
          recentlyRetracted: [],
        );

        await _updateVersion(
          'oxygen',
          '1.0.0',
          createdAt: (pv) => pv.createdAt.subtract(Duration(days: 7)),
        );
        await expectVersions(
          retractable: ['1.2.0', '2.0.0-dev'],
          recentlyRetracted: [],
        );

        final client = await createFakeAuthPubApiClient(
          email: adminAtPubDevEmail,
        );
        await expectApiException(
          client.setVersionOptions(
            'oxygen',
            '1.0.0',
            VersionOptions(isRetracted: true),
          ),
          status: 400,
          code: 'InvalidInput',
          message: 'Can\'t retract package "oxygen" version "1.0.0".',
        );
      },
    );

    testWithProfile(
      'wait too long after retraction',
      fn: () async {
        await expectVersions(
          retractable: ['1.0.0', '1.2.0', '2.0.0-dev'],
          recentlyRetracted: [],
        );
        final client = await createFakeAuthPubApiClient(
          email: adminAtPubDevEmail,
        );
        await client.setVersionOptions(
          'oxygen',
          '1.2.0',
          VersionOptions(isRetracted: true),
        );
        await expectVersions(
          retractable: ['1.0.0', '2.0.0-dev'],
          recentlyRetracted: ['1.2.0'],
        );

        await _updateVersion(
          'oxygen',
          '1.2.0',
          retractedAt: (pv) => pv.createdAt.subtract(Duration(days: 8)),
        );
        await expectVersions(
          retractable: ['1.0.0', '2.0.0-dev'],
          recentlyRetracted: [],
        );

        await expectApiException(
          client.setVersionOptions(
            'oxygen',
            '1.2.0',
            VersionOptions(isRetracted: false),
          ),
          status: 400,
          code: 'InvalidInput',
          message:
              'Can\'t undo retraction of package "oxygen" version "1.2.0".',
        );
      },
    );

    testWithProfile(
      'Successful',
      fn: () async {
        await expectVersions(
          retractable: ['1.0.0', '1.2.0', '2.0.0-dev'],
          recentlyRetracted: [],
        );
        final client = await createFakeAuthPubApiClient(
          email: adminAtPubDevEmail,
        );
        final orig = await client.getVersionOptions('oxygen', '1.2.0');
        expect(orig.isRetracted, isFalse);
        final origInfo = await client.packageVersionInfo('oxygen', '1.2.0');
        expect(origInfo.retracted, isNull);
        final p0Info = PackageData.fromJson(
          json.decode(utf8.decode(await client.listVersions('oxygen')))
              as Map<String, dynamic>,
        );
        expect(p0Info.latest.version, '1.2.0');

        final u1 = await client.setVersionOptions(
          'oxygen',
          '1.2.0',
          VersionOptions(isRetracted: true),
        );
        expect(u1.isRetracted, isTrue);
        final u1Info = await client.packageVersionInfo('oxygen', '1.2.0');
        expect(u1Info.retracted, isTrue);
        final v1 = await client.packageVersionInfo('oxygen', '1.0.0');
        expect(v1.retracted, isNull);
        await expectVersions(
          retractable: ['1.0.0', '2.0.0-dev'],
          recentlyRetracted: ['1.2.0'],
        );
        final p1Info = PackageData.fromJson(
          json.decode(utf8.decode(await client.listVersions('oxygen')))
              as Map<String, dynamic>,
        );
        expect(p1Info.latest.version, '1.0.0');

        final u2 = await client.setVersionOptions(
          'oxygen',
          '1.2.0',
          VersionOptions(isRetracted: true),
        );
        expect(u2.toJson(), u1.toJson());
        final u2Info = await client.packageVersionInfo('oxygen', '1.2.0');
        expect(u2Info.retracted, isTrue);
        await expectVersions(
          retractable: ['1.0.0', '2.0.0-dev'],
          recentlyRetracted: ['1.2.0'],
        );

        final u3 = await client.setVersionOptions(
          'oxygen',
          '1.2.0',
          VersionOptions(isRetracted: false),
        );
        expect(u3.toJson(), orig.toJson());
        final u3Info = await client.packageVersionInfo('oxygen', '1.2.0');
        expect(u3Info.retracted, isNull);
        await expectVersions(
          retractable: ['1.0.0', '1.2.0', '2.0.0-dev'],
          recentlyRetracted: [],
        );
        await asyncQueue.ongoingProcessing;
        final p3Info = PackageData.fromJson(
          json.decode(utf8.decode(await client.listVersions('oxygen')))
              as Map<String, dynamic>,
        );
        expect(p3Info.latest.version, '1.2.0');
      },
    );

    testWithProfile(
      'Updates latest version references',
      testProfile: TestProfile(
        defaultUser: 'admin@pub.dev',
        generatedPackages: [
          GeneratedTestPackage(
            name: 'oxygen',
            versions: [
              GeneratedTestVersion(version: '1.0.0'),
              GeneratedTestVersion(version: '1.2.0'),
              GeneratedTestVersion(version: '2.0.0-dev'),
              GeneratedTestVersion(version: '2.1.0-dev'),
            ],
          ),
        ],
      ),
      fn: () async {
        await expectVersions(
          retractable: ['1.0.0', '1.2.0', '2.0.0-dev', '2.1.0-dev'],
          recentlyRetracted: [],
        );
        final pkg = (await packageBackend.lookupPackageRow('oxygen'))!;
        expect(pkg.latestVersion, '1.2.0');

        final origLastVersionPublished = pkg.lastVersionPublishedAt;
        final origLatestPublished = pkg.latestPublishedAt;
        final origLatestPrereleasePublished = pkg.latestPrereleasePublishedAt;
        final pv200devPublished = (await packageBackend.lookupPackageVersion(
          'oxygen',
          '2.0.0-dev',
        ))!.createdAt;

        final client = await createFakeAuthPubApiClient(
          email: adminAtPubDevEmail,
        );
        final orig = await client.getVersionOptions('oxygen', '1.2.0');
        expect(orig.isRetracted, isFalse);
        final origInfo = await client.packageVersionInfo('oxygen', '1.2.0');
        expect(origInfo.retracted, isNull);

        // Retract latest
        final u1 = await client.setVersionOptions(
          'oxygen',
          '1.2.0',
          VersionOptions(isRetracted: true),
        );
        expect(u1.isRetracted, isTrue);
        final u1Info = await client.packageVersionInfo('oxygen', '1.2.0');
        expect(u1Info.retracted, isTrue);

        final pkg1 = (await packageBackend.lookupPackageRow('oxygen'))!;
        expect(pkg1.latestVersion, '1.0.0');
        expect(pkg1.latestPublishedAt, isNot(origLatestPublished));
        expect(pkg1.lastVersionPublishedAt, origLastVersionPublished);

        // Restore latest
        final u2 = await client.setVersionOptions(
          'oxygen',
          '1.2.0',
          VersionOptions(isRetracted: false),
        );
        expect(u2.isRetracted, isFalse);
        final u2Info = await client.packageVersionInfo('oxygen', '1.2.0');
        expect(u2Info.retracted, isNull);

        final pkg2 = (await packageBackend.lookupPackageRow('oxygen'))!;
        expect(pkg2.latestVersion, '1.2.0');
        expect(pkg2.latestPublishedAt, origLatestPublished);
        expect(pkg2.lastVersionPublishedAt, origLastVersionPublished);

        // Retract latest dev
        final u3 = await client.setVersionOptions(
          'oxygen',
          '2.1.0-dev',
          VersionOptions(isRetracted: true),
        );
        expect(u3.isRetracted, isTrue);
        final u3Info = await client.packageVersionInfo('oxygen', '2.1.0-dev');
        expect(u3Info.retracted, isTrue);

        final pkg3 = (await packageBackend.lookupPackageRow('oxygen'))!;
        expect(pkg3.latestPrereleaseVersion, '2.0.0-dev');
        expect(
          pkg3.latestPrereleasePublishedAt,
          isNot(origLatestPrereleasePublished),
        );
        expect(pkg3.latestPrereleasePublishedAt, pv200devPublished);
        expect(pkg3.lastVersionPublishedAt, origLastVersionPublished);

        // Retract all dev
        final u4 = await client.setVersionOptions(
          'oxygen',
          '2.0.0-dev',
          VersionOptions(isRetracted: true),
        );
        expect(u4.isRetracted, isTrue);
        final u4Info = await client.packageVersionInfo('oxygen', '2.0.0-dev');
        expect(u4Info.retracted, isTrue);

        final pkg4 = (await packageBackend.lookupPackageRow('oxygen'))!;
        expect(pkg4.latestPrereleaseVersion, '1.2.0');
        expect(pkg4.latestPrereleasePublishedAt, origLatestPublished);
        expect(pkg4.lastVersionPublishedAt, origLastVersionPublished);

        // Restore latest dev
        final u5 = await client.setVersionOptions(
          'oxygen',
          '2.1.0-dev',
          VersionOptions(isRetracted: false),
        );
        expect(u5.isRetracted, isFalse);
        final u5Info = await client.packageVersionInfo('oxygen', '2.1.0-dev');
        expect(u5Info.retracted, isNull);

        final pkg5 = (await packageBackend.lookupPackageRow('oxygen'))!;
        expect(pkg5.latestPrereleaseVersion, '2.1.0-dev');
        expect(pkg5.latestPrereleasePublishedAt, origLatestPrereleasePublished);
        expect(pkg5.lastVersionPublishedAt, origLastVersionPublished);

        // Retract all
        final u6 = await client.setVersionOptions(
          'oxygen',
          '1.2.0',
          VersionOptions(isRetracted: true),
        );
        expect(u6.isRetracted, isTrue);
        final u7 = await client.setVersionOptions(
          'oxygen',
          '1.0.0',
          VersionOptions(isRetracted: true),
        );
        expect(u7.isRetracted, isTrue);
        final u9 = await client.setVersionOptions(
          'oxygen',
          '2.1.0-dev',
          VersionOptions(isRetracted: true),
        );
        expect(u9.isRetracted, isTrue);
        final u6Info = await client.packageVersionInfo('oxygen', '1.0.0');
        final u7Info = await client.packageVersionInfo('oxygen', '1.2.0');
        final u8Info = await client.packageVersionInfo('oxygen', '2.0.0-dev');
        final u9Info = await client.packageVersionInfo('oxygen', '2.1.0-dev');
        expect(u6Info.retracted, isTrue);
        expect(u7Info.retracted, isTrue);
        expect(u8Info.retracted, isTrue);
        expect(u9Info.retracted, isTrue);

        final pkg6 = (await packageBackend.lookupPackageRow('oxygen'))!;
        expect(pkg6.latestVersion, '1.2.0');
        expect(pkg6.latestPrereleaseVersion, '2.1.0-dev');
        expect(pkg6.lastVersionPublishedAt, origLastVersionPublished);
        expect(pkg6.latestPrereleasePublishedAt, origLatestPrereleasePublished);
        expect(pkg6.lastVersionPublishedAt, origLastVersionPublished);
      },
    );
  });

  group('different combinations', () {
    final _testProfile = TestProfile(
      generatedPackages: [
        GeneratedTestPackage(
          name: 'pkg',
          versions: [
            GeneratedTestVersion(version: '1.2.0'),
            GeneratedTestVersion(version: '1.3.0-dev'),
            GeneratedTestVersion(version: '2.0.0-dev'),
          ],
        ),
        GeneratedTestPackage(name: 'oxygen'),
      ],
      defaultUser: adminAtPubDevEmail,
    );

    testWithProfile(
      'remove latest versions and then publish an old version number',
      testProfile: _testProfile,
      fn: () async {
        final client = await createFakeAuthPubApiClient(
          email: adminAtPubDevEmail,
        );
        await client.setVersionOptions(
          'pkg',
          '1.2.0',
          VersionOptions(isRetracted: true),
        );
        final pkg1 = (await packageBackend.lookupPackageRow('pkg'))!;
        expect(pkg1.latestVersion, '2.0.0-dev');

        await client.setVersionOptions(
          'pkg',
          '2.0.0-dev',
          VersionOptions(isRetracted: true),
        );
        final pkg2 = (await packageBackend.lookupPackageRow('pkg'))!;
        expect(pkg2.latestVersion, '1.3.0-dev');

        await client.setVersionOptions(
          'pkg',
          '1.3.0-dev',
          VersionOptions(isRetracted: true),
        );

        final pkg3 = (await packageBackend.lookupPackageRow('pkg'))!;
        expect(pkg3.latestVersion, '1.2.0');

        final pubspecContent = generatePubspecYaml('pkg', '0.1.0');
        await createPubApiClient(
          authToken: adminClientToken,
        ).uploadPackageBytes(
          await packageArchiveBytes(pubspecContent: pubspecContent),
        );

        final pkg4 = (await packageBackend.lookupPackageRow('pkg'))!;
        expect(pkg4.latestVersion, '0.1.0');
      },
    );
  });
}

Future<void> _updateVersion(
  String package,
  String version, {
  DateTime Function(PackageVersionRow pv)? createdAt,
  DateTime Function(PackageVersionRow pv)? retractedAt,
}) async {
  await primaryDatabase.transactWithRetry(serializable: true, (db) async {
    final pv = (await db.packageVersions.byKey(package, version).fetch())!;
    await db.packageVersions
        .byKey(package, version)
        .update(
          (_, set) => set(
            createdAt: (createdAt?.call(pv) ?? pv.createdAt).asExpr,
            retractedAt: (retractedAt?.call(pv) ?? pv.retractedAt).asExpr,
          ),
        )
        .execute();
    final p = (await db.packages.byKey(package).fetch())!;
    await packageBackend.updatePackageInTx(db, p);
  });
}
