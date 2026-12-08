// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:api_builder/_client_utils.dart' show RequestException;
import 'package:pub_dev/package/backend.dart';
import 'package:pub_dev/service/async_queue/async_queue.dart';
import 'package:test/test.dart';

import '../database/package_sql_utils.dart';
import '../shared/test_models.dart';
import '../shared/test_services.dart';
import 'backend_test_utils.dart';

void main() {
  group('concurrent uploads', () {
    Future<String> upload(String token, String package, String version) async {
      final bytes = await packageArchiveBytes(
        pubspecContent: generatePubspecYaml(package, version),
      );
      final rs = await createPubApiClient(
        authToken: token,
      ).uploadPackageBytes(bytes);
      // The post-upload tasks must not outlive the test.
      await asyncQueue.ongoingProcessing;
      return rs.success.message;
    }

    Future<List<String>> versionsOf(String package) async {
      final versions = await packageBackend.versionsOfPackage(package);
      return versions.map((v) => v.version).toList()..sort();
    }

    testWithProfile(
      'two new packages',
      fn: () async {
        final results = await Future.wait([
          upload(adminClientToken, 'new_one', '1.0.0'),
          upload(userClientToken, 'new_two', '1.0.0'),
        ]);
        for (final r in results) {
          expect(r, contains('Successfully uploaded'));
        }
        expect(await versionsOf('new_one'), ['1.0.0']);
        expect(await versionsOf('new_two'), ['1.0.0']);
        await expectPackageInSqlMatchesDatastore('new_one');
        await expectPackageInSqlMatchesDatastore('new_two');
      },
    );

    testWithProfile(
      'many new packages',
      fn: () async {
        final names = [for (var i = 0; i < 6; i++) 'bulk_pkg_$i'];
        await Future.wait([
          for (final name in names) upload(adminClientToken, name, '1.0.0'),
        ]);
        for (final name in names) {
          expect(await versionsOf(name), ['1.0.0']);
          await expectPackageInSqlMatchesDatastore(name);
        }
      },
    );

    testWithProfile(
      'two versions of the same new package',
      fn: () async {
        final results = await Future.wait([
          upload(adminClientToken, 'same_new', '1.0.0'),
          upload(adminClientToken, 'same_new', '1.1.0'),
        ]);
        for (final r in results) {
          expect(r, contains('Successfully uploaded'));
        }
        expect(await versionsOf('same_new'), ['1.0.0', '1.1.0']);
        final p = await packageBackend.lookupPackage('same_new');
        expect(p!.versionCount, 2);
        await expectPackageInSqlMatchesDatastore('same_new');
      },
    );

    testWithProfile(
      'three versions of the same existing package',
      fn: () async {
        final before = (await packageBackend.lookupPackage('oxygen'))!;
        await Future.wait([
          upload(adminClientToken, 'oxygen', '4.0.0'),
          upload(adminClientToken, 'oxygen', '4.1.0'),
          upload(adminClientToken, 'oxygen', '4.2.0'),
        ]);
        final p = (await packageBackend.lookupPackage('oxygen'))!;
        expect(p.versionCount, before.versionCount + 3);
        expect(
          await versionsOf('oxygen'),
          containsAll(['4.0.0', '4.1.0', '4.2.0']),
        );
        await expectPackageInSqlMatchesDatastore('oxygen');
      },
    );

    testWithProfile(
      'same version of the same package',
      fn: () async {
        final results = await Future.wait([
          for (var i = 0; i < 2; i++)
            _attempt(() => upload(adminClientToken, 'oxygen', '5.0.0')),
        ]);
        expect(results.where((r) => r == 'ok'), hasLength(1));
        expect(results.singleWhere((r) => r != 'ok'), '400:PackageRejected');
        final p = (await packageBackend.lookupPackage('oxygen'))!;
        expect(p.versionCount, 4);
        await expectPackageInSqlMatchesDatastore('oxygen');
      },
    );

    // The loser must be rejected by the ownership check (different versions),
    // or by the version check (same version), never accepted.
    //
    // With the same version, the loser may also see the package created by the
    // winner before its own authorization check, and fail as a non-owner.
    for (final (name, adminVersion, userVersion, expectedFailure) in [
      (
        'same version',
        '1.0.0',
        '1.0.0',
        anyOf('400:PackageRejected', '403:InsufficientPermissions'),
      ),
      (
        'different versions',
        '1.0.0',
        '1.0.1',
        equals('403:InsufficientPermissions'),
      ),
    ]) {
      testWithProfile(
        'different users creating the same new package, $name',
        fn: () async {
          final results = await Future.wait([
            _attempt(() => upload(adminClientToken, 'contested', adminVersion)),
            _attempt(() => upload(userClientToken, 'contested', userVersion)),
          ]);
          // Only the creator may own the package, the other must be rejected.
          expect(results.where((r) => r == 'ok'), hasLength(1));
          final failure = results.singleWhere((r) => r != 'ok');
          expect(failure, expectedFailure);
          final p = (await packageBackend.lookupPackage('contested'))!;
          expect(p.uploaders, hasLength(1));
          expect(p.versionCount, 1);
          final versions = await versionsOf('contested');
          expect(versions, hasLength(1));
          final pv = await packageBackend.lookupPackageVersion(
            'contested',
            versions.single,
          );
          expect(p.uploaders, [pv!.uploader]);
          await expectPackageInSqlMatchesDatastore('contested');
        },
      );
    }
  });
}

/// Returns `'ok'` if [fn] succeeds, otherwise `'<status>:<code>'` of the
/// rejection.
Future<String> _attempt(Future<void> Function() fn) async {
  try {
    await fn();
    return 'ok';
  } on RequestException catch (e) {
    return '${e.status}:${e.bodyAsJson()['error']['code']}';
  }
}
