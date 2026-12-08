// Copyright (c) 2015, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

@Timeout(Duration(seconds: 15))
library;

import 'dart:async';

import 'package:_pub_shared/data/package_api.dart';
import 'package:clock/clock.dart';
import 'package:gcloud/db.dart';
import 'package:pub_dev/account/backend.dart';
import 'package:pub_dev/audit/backend.dart';
import 'package:pub_dev/database/database.dart';
import 'package:pub_dev/database/schema.dart';
import 'package:pub_dev/fake/backend/fake_auth_provider.dart';
import 'package:pub_dev/fake/backend/fake_email_sender.dart';
import 'package:pub_dev/package/backend.dart';
import 'package:pub_dev/package/models.dart';
import 'package:pub_dev/shared/exceptions.dart';
import 'package:test/test.dart';
import 'package:typed_sql/typed_sql.dart' hide AuthenticationException;

import '../database/package_sql_utils.dart';
import '../shared/handlers_test_utils.dart';
import '../shared/test_models.dart';
import '../shared/test_services.dart';

void main() {
  group('backend', () {
    group('Backend.latestPackageVersions', () {
      testWithProfile(
        'all packages',
        fn: () async {
          final list = await packageBackend.latestPackageVersions(limit: 100);
          expect(list.map((pv) => pv.qualifiedVersionKey.toString()), [
            'oxygen/2.0.0-dev',
            'oxygen/1.2.0',
            'oxygen/1.0.0',
            'flutter_titanium/1.10.0',
            'neon/1.0.0',
            'flutter_titanium/1.9.0',
          ]);
        },
      );

      testWithProfile(
        'empty',
        fn: () async {
          final list = await packageBackend.latestPackageVersions(
            offset: 200,
            limit: 1,
          );
          expect(list, isEmpty);
        },
      );
    });

    group('Backend.lookupPackage', () {
      testWithProfile(
        'exists',
        fn: () async {
          final p = (await packageBackend.lookupPackage('oxygen'))!;
          expect(p, isNotNull);
          expect(p.name, 'oxygen');
          expect(p.latestVersion, isNotNull);
        },
      );

      testWithProfile(
        'does not exists',
        fn: () async {
          final p = await packageBackend.lookupPackage('not_yet_a_package');
          expect(p, isNull);
        },
      );
    });

    group('Backend.lookupPackageVersion', () {
      testWithProfile(
        'exists',
        fn: () async {
          final p = (await packageBackend.lookupPackage('oxygen'))!;
          final pv = (await packageBackend.lookupPackageVersion(
            'oxygen',
            p.latestVersion!,
          ))!;
          expect(pv, isNotNull);
          expect(pv.package, 'oxygen');
          expect(pv.version, p.latestVersion);
          expect(pv.sha256, hasLength(32));
          // making sure that we have at least one non-zero value in it
          expect(pv.sha256, anyElement(greaterThan(0)));
        },
      );

      testWithProfile(
        'package does not exists',
        fn: () async {
          final pv = await packageBackend.lookupPackageVersion(
            'not_yet_a_package',
            '1.0.0',
          );
          expect(pv, isNull);
        },
      );

      testWithProfile(
        'version does not exists',
        fn: () async {
          final pv = await packageBackend.lookupPackageVersion(
            'oxygen',
            '0.0.0-dev',
          );
          expect(pv, isNull);
        },
      );
    });

    group('Backend.getAssets', () {
      testWithProfile(
        'returns sorted asset kinds',
        fn: () async {
          final assets = await packageBackend.getAssets('oxygen', '1.2.0');
          expect(assets, isNotEmpty);
          expect(assets, contains('readme'));
          expect(assets, [...assets!]..sort());
        },
      );

      testWithProfile(
        'canonicalizes the version',
        fn: () async {
          expect(
            await packageBackend.getAssets('oxygen', '01.02.0'),
            await packageBackend.getAssets('oxygen', '1.2.0'),
          );
        },
      );

      testWithProfile(
        'invalid version',
        fn: () async {
          expect(
            await packageBackend.getAssets('oxygen', 'not-a-version'),
            isNull,
          );
        },
      );

      testWithProfile(
        'missing version',
        fn: () async {
          expect(await packageBackend.getAssets('oxygen', '0.0.0-dev'), isNull);
          expect(
            await packageBackend.getAssets('missing_pkg', '1.0.0'),
            isNull,
          );
        },
      );

      testWithProfile(
        'version without assets',
        fn: () async {
          await primaryDatabase.withRetry(
            (db) => db.packageVersionAssets
                .where((a) => a.package.equalsValue('oxygen'))
                .where((a) => a.version.equalsValue('1.2.0'))
                .delete()
                .execute(),
          );
          expect(await packageBackend.getAssets('oxygen', '1.2.0'), isEmpty);
        },
      );
    });

    group('Backend.lookupLatestVersions', () {
      testWithProfile(
        'two packages',
        fn: () async {
          final list = await packageBackend.lookupVersions([
            QualifiedVersionKey(package: 'oxygen', version: '1.2.0'),
            QualifiedVersionKey(package: 'neon', version: '1.0.0'),
          ]);
          expect(list.map((pv) => pv!.qualifiedVersionKey.toString()), [
            'oxygen/1.2.0',
            'neon/1.0.0',
          ]);
        },
      );

      testWithProfile(
        'empty input',
        fn: () async {
          expect(await packageBackend.lookupVersions([]), isEmpty);
        },
      );

      testWithProfile(
        'missing versions and duplicate keys',
        fn: () async {
          final list = await packageBackend.lookupVersions([
            QualifiedVersionKey(package: 'oxygen', version: '1.2.0'),
            QualifiedVersionKey(package: 'oxygen', version: '0.0.1'),
            QualifiedVersionKey(package: 'oxygen', version: '1.2.0'),
            QualifiedVersionKey(package: 'not_a_package', version: '1.0.0'),
          ]);
          expect(list.map((pv) => pv?.qualifiedVersionKey.toString()), [
            'oxygen/1.2.0',
            null,
            'oxygen/1.2.0',
            null,
          ]);
        },
      );

      testWithProfile(
        'more keys than a single chunk',
        fn: () async {
          final keys = [
            QualifiedVersionKey(package: 'oxygen', version: '1.2.0'),
            for (var i = 0; i < 250; i++)
              QualifiedVersionKey(package: 'oxygen', version: '9.0.$i'),
            QualifiedVersionKey(package: 'neon', version: '1.0.0'),
          ];
          final list = await packageBackend.lookupVersions(keys);
          expect(list, hasLength(keys.length));
          expect(list.first!.qualifiedVersionKey.toString(), 'oxygen/1.2.0');
          expect(list.last!.qualifiedVersionKey.toString(), 'neon/1.0.0');
          expect(list.skip(1).take(250).every((pv) => pv == null), isTrue);
        },
      );
    });

    group('Backend.versionsOfPackage', () {
      testWithProfile(
        'exists',
        fn: () async {
          final list = await packageBackend.versionsOfPackage('oxygen');
          final values = list.map((pv) => pv.version).toList();
          values.sort();
          expect(values, ['1.0.0', '1.2.0', '2.0.0-dev']);
        },
      );

      testWithProfile(
        'package does not exists',
        fn: () async {
          final list = await packageBackend.versionsOfPackage(
            'not_yet_a_package',
          );
          expect(list, isEmpty);
        },
      );
    });

    group('Backend.downloadUrl', () {
      testWithProfile(
        'no escape needed',
        fn: () async {
          final url = await packageBackend.downloadUrl('oxygen', '2.0.8');
          expect(
            url.toString(),
            contains(
              '/fake-exported-apis/latest/api/archives/oxygen-2.0.8.tar.gz',
            ),
          );
        },
      );

      testWithProfile(
        'version escape needed',
        fn: () async {
          final url = await packageBackend.downloadUrl('oxygen', '2.0.8+5');
          expect(
            url.toString(),
            contains(
              '/fake-exported-apis/latest/api/archives/oxygen-2.0.8+5.tar.gz',
            ),
          );
        },
      );
    });

    group('Backend.listPackagesUpdatedSince', () {
      testWithProfile(
        'paginated results match across batch sizes',
        fn: () async {
          final since = DateTime(2000);
          final all = await packageBackend
              .listPackagesUpdatedSince(since)
              .toList();
          expect(all.map((e) => e.name).toSet(), {
            'flutter_titanium',
            'neon',
            'oxygen',
          });
          // ordered by updated (desc), then name (asc)
          for (var i = 1; i < all.length; i++) {
            final a = all[i - 1];
            final b = all[i];
            expect(
              a.updated.isAfter(b.updated) ||
                  (a.updated == b.updated && a.name.compareTo(b.name) < 0),
              isTrue,
            );
          }

          final paged = await packageBackend
              .listPackagesUpdatedSince(since, batchSize: 1)
              .toList();
          expect(paged.map((e) => e.name), all.map((e) => e.name));
        },
      );

      testWithProfile(
        'pagination is stable across identical updated timestamps',
        fn: () async {
          final tie = DateTime.utc(2030, 1, 1);
          await primaryDatabase.transactWithRetry((db) async {
            await db.packages
                .update((_, set) => set(updatedAt: tie.asExpr))
                .execute();
            await db.packages
                .where((p) => p.name.equalsValue('neon'))
                .update(
                  (_, set) => set(
                    updatedAt: tie.subtract(const Duration(days: 1)).asExpr,
                  ),
                )
                .execute();
          });
          final all = await packageBackend
              .listPackagesUpdatedSince(DateTime(2000))
              .toList();
          expect(all.map((e) => e.name), [
            'flutter_titanium',
            'oxygen',
            'neon',
          ]);
          expect(all.first.updated, tie);

          for (final batchSize in [1, 2, 3]) {
            final paged = await packageBackend
                .listPackagesUpdatedSince(DateTime(2000), batchSize: batchSize)
                .toList();
            expect(paged.map((e) => e.name), [
              'flutter_titanium',
              'oxygen',
              'neon',
            ], reason: 'batchSize: $batchSize');
          }
        },
      );

      testWithProfile(
        'since is exclusive',
        fn: () async {
          final all = await packageBackend
              .listPackagesUpdatedSince(DateTime(2000))
              .toList();
          final newest = all.first.updated;
          final after = await packageBackend
              .listPackagesUpdatedSince(newest, batchSize: 1)
              .toList();
          expect(after, isEmpty);
          final before = await packageBackend
              .listPackagesUpdatedSince(
                newest.subtract(const Duration(milliseconds: 1)),
                batchSize: 1,
              )
              .toList();
          expect(before.map((e) => e.name), contains(all.first.name));
        },
      );
    });

    group('Backend.allPackages', () {
      testWithProfile(
        'batching does not change the result',
        fn: () async {
          final names = await packageBackend.allPackageNames().toList();
          expect(names, ['flutter_titanium', 'neon', 'oxygen']);
          final rows = await packageBackend.allPackages(batchSize: 1).toList();
          expect(rows.map((r) => r.name), names);
          for (final r in rows) {
            final p = (await packageBackend.lookupPackage(r.name))!;
            expect(r.getTags().toSet(), p.getTags().toSet());
          }
        },
      );
    });

    group('Backend.listPackagesForUser', () {
      testWithProfile(
        'paginates with next',
        fn: () async {
          final user = await accountBackend.lookupUserByEmail(
            adminAtPubDevEmail,
          );
          final all = await packageBackend
              .streamPackagesWhereUserIsUploader(user.userId)
              .toList();
          expect(all, ['flutter_titanium', 'oxygen']);

          final first = await packageBackend.listPackagesForUser(
            user.userId,
            limit: 1,
          );
          expect(first.packages, ['flutter_titanium']);
          expect(first.nextPackage, 'oxygen');

          final second = await packageBackend.listPackagesForUser(
            user.userId,
            limit: 1,
            next: first.nextPackage,
          );
          expect(second.packages, ['oxygen']);
          expect(second.nextPackage, isNull);

          final full = await packageBackend.listPackagesForUser(
            user.userId,
            limit: 2,
          );
          expect(full.packages, ['flutter_titanium', 'oxygen']);
          expect(full.nextPackage, isNull);
        },
      );

      testWithProfile(
        'unknown user has no packages',
        fn: () async {
          final page = await packageBackend.listPackagesForUser('unknown-user');
          expect(page.packages, isEmpty);
          expect(page.nextPackage, isNull);
        },
      );
    });
  });

  group('backend.repository', () {
    group('api no longer supported', () {
      testWithProfile(
        'uploader add',
        fn: () async {
          final rs = createPubApiClient().addUploader('oxygen');
          await expectApiException(
            rs,
            status: 403,
            code: 'OperationForbidden',
            message: 'https://pub.dev/packages/oxygen/admin',
          );
        },
      );

      testWithProfile(
        'uploader remove',
        fn: () async {
          final rs = createPubApiClient().removeUploader(
            'oxygen',
            'admin@pub.dev',
          );
          await expectApiException(
            rs,
            status: 403,
            code: 'OperationForbidden',
            message: 'https://pub.dev/packages/oxygen/admin',
          );
        },
      );
    });

    group('invite uploader', () {
      testWithProfile(
        'not logged in',
        fn: () async {
          final rs = packageBackend.inviteUploader(
            'oxygen',
            InviteUploaderRequest(email: 'a@b.com'),
          );
          await expectLater(rs, throwsA(isA<AuthenticationException>()));
        },
      );

      testWithProfile(
        'not authorized',
        fn: () async {
          await withFakeAuthRequestContext('foo@bar.com', () async {
            final rs = packageBackend.inviteUploader(
              'oxygen',
              InviteUploaderRequest(email: 'a@b.com'),
            );
            await expectLater(rs, throwsA(isA<AuthorizationException>()));
          });
        },
      );

      testWithProfile(
        'package does not exist',
        fn: () async {
          await withFakeAuthRequestContext(adminAtPubDevEmail, () async {
            final rs = packageBackend.inviteUploader(
              'no_package',
              InviteUploaderRequest(email: 'a@b.com'),
            );
            await expectLater(rs, throwsA(isA<NotFoundException>()));
          });
        },
      );

      testWithProfile(
        'already exists',
        fn: () async {
          await withFakeAuthRequestContext(adminAtPubDevEmail, () async {
            Future<void> verify(String email) async {
              final rs = packageBackend.inviteUploader(
                'oxygen',
                InviteUploaderRequest(email: email),
              );
              await expectLater(
                rs,
                throwsA(
                  isA<InvalidInputException>().having(
                    (e) => '$e',
                    'text',
                    'InvalidInput(400): `${email.toLowerCase()}` is already an uploader.',
                  ),
                ),
              );
              final p = (await packageBackend.lookupPackage('oxygen'))!;
              final emails = await accountBackend.getEmailsOfUserIds(
                p.uploaders!,
              );
              expect(emails.toSet(), {'admin@pub.dev'});
            }

            await verify('admin@pub.dev');
            await verify('Admin@Pub.Dev');
          });
        },
      );

      testWithProfile(
        'successful',
        fn: () async {
          await withFakeAuthRequestContext(adminAtPubDevEmail, () async {
            final newUploader = 'somebody@example.com';
            final rs = await packageBackend.inviteUploader(
              'oxygen',
              InviteUploaderRequest(email: newUploader),
            );
            expect(rs.emailSent, isTrue);

            // uploaders do not change yet
            final p = (await packageBackend.lookupPackage('oxygen'))!;
            expect(p.uploaders, hasLength(1));

            expect(fakeEmailSender.sentMessages, hasLength(1));
            final email = fakeEmailSender.sentMessages.single;
            expect(email.recipients.single.email, 'somebody@example.com');
            expect(
              email.subject,
              'You have a new invitation to confirm on pub.dev',
            );
            expect(
              email.bodyText,
              contains(
                'admin@pub.dev has invited you to be an uploader of the package oxygen.\n',
              ),
            );
          });
        },
      );
    });

    group('GCloudRepository.removeUploader', () {
      testWithProfile(
        'not logged in',
        fn: () async {
          final rs = packageBackend.removeUploader('oxygen', 'admin@pub.dev');
          await expectLater(rs, throwsA(isA<AuthenticationException>()));
        },
      );

      testWithProfile(
        'not authorized',
        fn: () async {
          await withFakeAuthRequestContext('foo@bar.com', () async {
            final rs = packageBackend.removeUploader('oxygen', 'admin@pub.dev');
            await expectLater(rs, throwsA(isA<AuthorizationException>()));
          });
        },
      );

      testWithProfile(
        'package does not exist',
        fn: () async {
          await withFakeAuthRequestContext(adminAtPubDevEmail, () async {
            final rs = packageBackend.removeUploader(
              'non_hydrogen',
              'user@pub.dev',
            );
            await expectLater(rs, throwsA(isA<NotFoundException>()));
          });
        },
      );

      testWithProfile(
        'cannot remove last uploader',
        fn: () async {
          await withFakeAuthRequestContext(adminAtPubDevEmail, () async {
            final rs = packageBackend.removeUploader('oxygen', 'admin@pub.dev');
            await expectLater(
              rs,
              throwsA(
                isException.having(
                  (e) => '$e',
                  'toString',
                  'OperationForbidden(403): Cannot remove last uploader of a package.',
                ),
              ),
            );
          });
        },
      );

      testWithProfile(
        'cannot remove nonexistent uploader',
        fn: () async {
          await withFakeAuthRequestContext(adminAtPubDevEmail, () async {
            final rs = packageBackend.removeUploader('oxygen', 'foo2@bar.com');
            await expectLater(
              rs,
              throwsA(
                isException.having(
                  (e) => '$e',
                  'toString',
                  'NotFound(404): Could not find `uploader: foo2@bar.com`.',
                ),
              ),
            );
          });
        },
      );

      testWithProfile(
        'cannot remove self',
        fn: () async {
          // adding extra uploader for the scope of this test
          final pkg = (await packageBackend.lookupPackage('oxygen'))!;
          final user = await accountBackend.lookupUserByEmail('user@pub.dev');
          pkg.addUploader(user.userId);
          await dbService.commit(inserts: [pkg]);

          await withFakeAuthRequestContext(adminAtPubDevEmail, () async {
            final rs = packageBackend.removeUploader('oxygen', 'admin@pub.dev');
            await expectLater(
              rs,
              throwsA(
                isException.having(
                  (e) => '$e',
                  'toString',
                  'OperationForbidden(403): Self-removal is not allowed. Use another account to remove this email address.',
                ),
              ),
            );
          });
        },
      );

      testWithProfile(
        'successful',
        fn: () async {
          // adding extra uploader for the scope of this test
          final pkg = (await packageBackend.lookupPackage('oxygen'))!;
          final user = await accountBackend.lookupUserByEmail('user@pub.dev');
          pkg.addUploader(user.userId);
          await dbService.commit(inserts: [pkg]);

          // verify before change
          final pkg2 = (await packageBackend.lookupPackage('oxygen'))!;
          expect(pkg2.uploaders, contains(user.userId));

          await withFakeAuthRequestContext(adminAtPubDevEmail, () async {
            await packageBackend.removeUploader('oxygen', 'user@pub.dev');
          });

          // verify after change
          final pkg3 = (await packageBackend.lookupPackage('oxygen'))!;
          expect(pkg3.uploaders, isNot(contains(user.userId)));
          await expectPackageInSqlMatchesDatastore('oxygen');

          // check audit log record
          final page = await auditBackend.listRecordsForPackage('oxygen');
          expect(
            page.records.map((e) => e.summary),
            contains(
              '`admin@pub.dev` removed `user@pub.dev` from the uploaders of package `oxygen`.',
            ),
          );
        },
      );
    });

    group('GCloudRepository.lookupVersion', () {
      testWithProfile(
        'package not found',
        fn: () async {
          final rs = packageBackend.lookupVersion('not_hydrogen', '1.0.0');
          await expectLater(rs, throwsA(isA<NotFoundException>()));
        },
      );

      testWithProfile(
        'version not found',
        fn: () async {
          final rs = packageBackend.lookupVersion('oxygen', '0.3.0');
          await expectLater(rs, throwsA(isA<NotFoundException>()));
        },
      );

      testWithProfile(
        'successful',
        fn: () async {
          final version = await packageBackend.lookupVersion('oxygen', '1.0.0');
          expect(version, isNotNull);
          expect(version.version, '1.0.0');
          expect(version.archiveSha256, isNotEmpty);
        },
      );
    });

    group('listVersions', () {
      testWithProfile(
        'not found',
        fn: () async {
          final rs = packageBackend.listVersions('non_hydrogen');
          await expectLater(rs, throwsA(isA<NotFoundException>()));
        },
      );

      testWithProfile(
        'found',
        fn: () async {
          final pd = await packageBackend.listVersions('oxygen');
          expect(pd.versions, isNotEmpty);
          expect(pd.latest.version, '1.2.0');
          expect(pd.isDiscontinued, isNull);
          // checking versions order
          expect(pd.versions.map((v) => v.version), [
            '1.0.0',
            '1.2.0',
            '2.0.0-dev',
          ]);
          expect(pd.descendingVersions.map((v) => v.version), [
            '2.0.0-dev',
            '1.2.0',
            '1.0.0',
          ]);
          // check hash differs
          final hashes = pd.versions.map((e) => e.archiveSha256).toSet();
          expect(hashes, hasLength(pd.versions.length));
          for (final hash in hashes) {
            expect(hash, hasLength(64));
          }
        },
      );

      testWithProfile(
        'isDiscontinued',
        fn: () async {
          await withFakeAuthRequestContext(
            adminAtPubDevEmail,
            () => packageBackend.updateOptions(
              'oxygen',
              PkgOptions(isDiscontinued: true),
            ),
          );
          final pd = await packageBackend.listVersions('oxygen');
          expect(pd.isDiscontinued, isTrue);
        },
      );
    });

    group('options', () {
      testWithProfile(
        'discontinued',
        fn: () async {
          await withFakeAuthRequestContext(adminAtPubDevEmail, () async {
            await packageBackend.updateOptions(
              'oxygen',
              PkgOptions(isDiscontinued: true),
            );
            final p = (await packageBackend.lookupPackage('oxygen'))!;
            expect(p.isDiscontinued, isTrue);
            expect(p.replacedBy, isNull);
            expect(p.isUnlisted, isFalse);
          });
        },
      );

      testWithProfile(
        'replaced by - without discontinued',
        fn: () async {
          await withFakeAuthRequestContext(adminAtPubDevEmail, () async {
            final rs = packageBackend.updateOptions(
              'oxygen',
              PkgOptions(replacedBy: 'neon'),
            );
            await expectLater(
              rs,
              throwsA(
                isA<InvalidInputException>().having(
                  (e) => '$e',
                  'text',
                  'InvalidInput(400): "replacedBy" must be set only with "isDiscontinued": true.',
                ),
              ),
            );
          });
        },
      );

      testWithProfile(
        'replaced by - with discontinued=false',
        fn: () async {
          await withFakeAuthRequestContext(adminAtPubDevEmail, () async {
            final rs = packageBackend.updateOptions(
              'oxygen',
              PkgOptions(isDiscontinued: false, replacedBy: 'neon'),
            );
            await expectLater(
              rs,
              throwsA(
                isA<InvalidInputException>().having(
                  (e) => '$e',
                  'text',
                  'InvalidInput(400): "replacedBy" must be set only with "isDiscontinued": true.',
                ),
              ),
            );
          });
        },
      );

      testWithProfile(
        'replaced by - same package',
        fn: () async {
          await withFakeAuthRequestContext(adminAtPubDevEmail, () async {
            final rs = packageBackend.updateOptions(
              'oxygen',
              PkgOptions(isDiscontinued: true, replacedBy: 'oxygen'),
            );
            await expectLater(
              rs,
              throwsA(
                isA<InvalidInputException>().having(
                  (e) => '$e',
                  'text',
                  'InvalidInput(400): "replacedBy" must point to a different package.',
                ),
              ),
            );
          });
        },
      );

      testWithProfile(
        'replaced by - with invalid / nonexistent package',
        fn: () async {
          await withFakeAuthRequestContext(adminAtPubDevEmail, () async {
            final rs = packageBackend.updateOptions(
              'oxygen',
              PkgOptions(isDiscontinued: true, replacedBy: 'no such package'),
            );
            await expectLater(
              rs,
              throwsA(
                isA<InvalidInputException>().having(
                  (e) => '$e',
                  'text',
                  'InvalidInput(400): Package specified by "replaceBy" does not exists.',
                ),
              ),
            );
          });
        },
      );

      testWithProfile(
        'replaced by - other package is discontinued too',
        fn: () async {
          await withFakeAuthRequestContext(adminAtPubDevEmail, () async {
            await packageBackend.updateOptions(
              'oxygen',
              PkgOptions(isDiscontinued: true, replacedBy: 'neon'),
            );
            final rs = packageBackend.updateOptions(
              'flutter_titanium',
              PkgOptions(isDiscontinued: true, replacedBy: 'oxygen'),
            );
            await expectLater(
              rs,
              throwsA(
                isA<InvalidInputException>().having(
                  (e) => '$e',
                  'text',
                  'InvalidInput(400): Package specified by "replaceBy" must not be discontinued.',
                ),
              ),
            );
          });
        },
      );

      testWithProfile(
        'replaced by - success',
        fn: () async {
          await withFakeAuthRequestContext(adminAtPubDevEmail, () async {
            await packageBackend.updateOptions(
              'oxygen',
              PkgOptions(isDiscontinued: true, replacedBy: 'neon'),
            );
            final p = (await packageBackend.lookupPackage('oxygen'))!;
            expect(p.isDiscontinued, isTrue);
            expect(p.replacedBy, 'neon');
            expect(p.isUnlisted, isFalse);

            await packageBackend.updateOptions(
              'oxygen',
              PkgOptions(isDiscontinued: true),
            );
            final p1 = (await packageBackend.lookupPackage('oxygen'))!;
            expect(p1.isDiscontinued, isTrue);
            expect(p1.replacedBy, isNull);
            expect(p1.isUnlisted, isFalse);

            // check audit log record
            final page = await auditBackend.listRecordsForPackage('oxygen');
            expect(
              page.records.map((e) => e.summary),
              contains(
                '`admin@pub.dev` updated `replacedBy` of package `oxygen`.',
              ),
            );

            await packageBackend.updateOptions(
              'oxygen',
              PkgOptions(isDiscontinued: false),
            );
            final p2 = (await packageBackend.lookupPackage('oxygen'))!;
            expect(p2.isDiscontinued, isFalse);
            expect(p2.replacedBy, isNull);
            expect(p2.isUnlisted, isFalse);
          });
        },
      );

      testWithProfile(
        'unlisted',
        fn: () async {
          await withFakeAuthRequestContext(adminAtPubDevEmail, () async {
            await packageBackend.updateOptions(
              'oxygen',
              PkgOptions(isUnlisted: true),
            );
            final p = (await packageBackend.lookupPackage('oxygen'))!;
            expect(p.isDiscontinued, isFalse);
            expect(p.replacedBy, isNull);
            expect(p.isUnlisted, isTrue);
          });
        },
      );
    });
  });

  group('GitHub tagPattern', () {
    test('verifyTagPattern: valid inputs', () {
      final values = [
        '{{version}}',
        'v{{version}}',
        '{{version}}v',
        'package-{{version}}',
        'package-v{{version}}',
        'package-v{{version}}-postfix',
        'abc/def-{{version}}',
        '{{version}}-abc/def',
      ];
      for (final value in values) {
        verifyTagPattern(tagPattern: value);
      }
    });

    test('verifyTagPattern: invalid inputs', () {
      final values = [
        '', // empty pattern is not allowed
        '{{version}}{{version}}', // two {{version}} is not allowed
        '%-{{version}}', // % is not allowed
      ];
      for (final value in values) {
        expect(
          () => verifyTagPattern(tagPattern: value),
          throwsA(isA<InvalidInputException>()),
        );
      }
    });

    test('verifyTagPatternWithRef: valid inputs', () {
      final values = [
        ('{{version}}', 'refs/tags/1.0.0'),
        ('pkg-v{{version}}', 'refs/tags/pkg-v1.0.0'),
        ('dir/pkg-v{{version}}', 'refs/tags/dir/pkg-v1.0.0'),
      ];
      for (final value in values) {
        verifyTagPatternWithRef(
          tagPattern: value.$1,
          ref: value.$2,
          newVersion: '1.0.0',
        );
      }
    });

    test('verifyTagPatternWithRef: invalid inputs', () {
      final values = [
        ('v{{version}}', 'refs/tags/1.0.0'), // does not match `v` prefix
        ('v{{version}}', 'refs/x/v1.0.0'), // missing refs/tags
        ('dir/{{version}}', 'refs/tags/v1.0.0'), // missing dir/ prefix
      ];
      for (final value in values) {
        expect(
          () => verifyTagPatternWithRef(
            tagPattern: value.$1,
            ref: value.$2,
            newVersion: '1.0.0',
          ),
          throwsA(isA<AuthorizationException>()),
        );
      }
    });
  });

  testWithProfile(
    'stale package snapshot does not overwrite newer SQL state',
    fn: () async {
      final stale = (await packageBackend.lookupPackage('oxygen'))!;
      final newer = (await packageBackend.lookupPackage('oxygen'))!
        ..updated = clock.now().toUtc().add(const Duration(minutes: 1))
        ..isDiscontinued = true;
      await dbService.commit(inserts: [newer]);
      await packageBackend.mirrorPackageToSql(newer);
      await packageBackend.mirrorPackageToSql(stale);

      final row = await primaryDatabase.withRetry(
        (db) => db.packages.byKey('oxygen').fetch(),
      );
      expect(row!.isDiscontinued, true);
      expect(row.updatedAt.isAtSameMomentAs(newer.updated!), true);
    },
  );

  group('package admin checks with diverged SQL and Datastore', () {
    Future<String> userIdOf(String email) async =>
        (await accountBackend.lookupUserByEmail(email)).userId;

    /// Updates only the Datastore entity of [package] (SQL stays as it was).
    Future<void> updateDatastoreOnly(
      String package,
      void Function(Package p) fn,
    ) async {
      final p = (await packageBackend.lookupPackage(package))!;
      fn(p);
      await dbService.commit(inserts: [p]);
    }

    /// Checks both variants of the admin check against the current state.
    Future<void> expectAdmin(
      String package,
      String userId,
      bool expected,
    ) async {
      final entity = (await packageBackend.lookupPackage(package))!;
      final row = (await packageBackend.lookupPackageRow(package))!;
      expect(
        await packageBackend.isPackageAdmin(entity, userId),
        expected,
        reason: 'isPackageAdmin',
      );
      expect(
        await packageBackend.isPackageRowAdmin(row, userId),
        expected,
        reason: 'isPackageRowAdmin',
      );
    }

    testWithProfile(
      'consistent state: uploader and publisher admin are granted',
      fn: () async {
        final adminId = await userIdOf(adminAtPubDevEmail);
        final userId = await userIdOf(userAtPubDevEmail);
        await expectAdmin('oxygen', adminId, true);
        await expectAdmin('oxygen', userId, false);
        await expectAdmin('neon', adminId, true);
        await expectAdmin('neon', userId, false);
      },
    );

    testWithProfile(
      'SQL grants, Datastore moderated: denied',
      fn: () async {
        final adminId = await userIdOf(adminAtPubDevEmail);
        for (final name in ['oxygen', 'neon']) {
          await updateDatastoreOnly(name, (p) {
            p.isModerated = true;
            p.moderatedAt = clock.now().toUtc();
          });
          final row = (await packageBackend.lookupPackageRow(name))!;
          expect(row.isModerated, false);
          expect(await packageBackend.isPackageRowAdmin(row, adminId), false);
        }
      },
    );

    testWithProfile(
      'SQL grants uploader, Datastore moved to a publisher: denied',
      fn: () async {
        final adminId = await userIdOf(adminAtPubDevEmail);
        // package-publisher-set does not clear the uploaders
        await updateDatastoreOnly('oxygen', (p) => p.publisherId = 'other.com');
        final row = (await packageBackend.lookupPackageRow('oxygen'))!;
        expect(row.publisherId, isNull);
        expect(await packageBackend.isPackageRowAdmin(row, adminId), false);
      },
    );

    testWithProfile(
      'SQL grants uploader, Datastore removed the uploader: denied',
      fn: () async {
        final adminId = await userIdOf(adminAtPubDevEmail);
        final userId = await userIdOf(userAtPubDevEmail);
        await updateDatastoreOnly('oxygen', (p) => p.uploaders = [userId]);
        final row = (await packageBackend.lookupPackageRow('oxygen'))!;
        expect(await packageBackend.lookupPackageUploaders('oxygen'), [
          adminId,
        ]);
        expect(await packageBackend.isPackageRowAdmin(row, adminId), false);
      },
    );

    testWithProfile(
      'SQL grants publisher admin, Datastore moved to another publisher: denied',
      fn: () async {
        final adminId = await userIdOf(adminAtPubDevEmail);
        await updateDatastoreOnly('neon', (p) => p.publisherId = 'other.com');
        final row = (await packageBackend.lookupPackageRow('neon'))!;
        expect(row.publisherId, 'example.com');
        expect(await packageBackend.isPackageRowAdmin(row, adminId), false);
      },
    );

    testWithProfile(
      'SQL grants publisher admin, Datastore removed from publisher: denied',
      fn: () async {
        final adminId = await userIdOf(adminAtPubDevEmail);
        final userId = await userIdOf(userAtPubDevEmail);
        await updateDatastoreOnly('neon', (p) {
          p.publisherId = null;
          p.uploaders = [userId];
        });
        final row = (await packageBackend.lookupPackageRow('neon'))!;
        expect(row.publisherId, 'example.com');
        expect(await packageBackend.isPackageRowAdmin(row, adminId), false);
      },
    );

    testWithProfile(
      'SQL denies, Datastore grants: denied',
      fn: () async {
        final userId = await userIdOf(userAtPubDevEmail);
        await updateDatastoreOnly('oxygen', (p) => p.uploaders = [userId]);
        final row = (await packageBackend.lookupPackageRow('oxygen'))!;
        expect(
          await packageBackend.lookupPackageUploaders('oxygen'),
          isNot(contains(userId)),
        );
        expect(await packageBackend.isPackageRowAdmin(row, userId), false);
      },
    );
  });

  Future<Set<String>> sqlVersionsOf(String package) async {
    final rows = await primaryDatabase.withRetry(
      (db) => db.packageVersions
          .where((v) => v.package.equalsValue(package))
          .select((v) => (v.version,))
          .fetch(),
    );
    return rows.toSet();
  }

  Future<Set<String>> datastoreVersionsOf(String package) async {
    return (await packageBackend.datastoreVersionsOfPackage(
      package,
    )).map((v) => v.version!).toSet();
  }

  testWithProfile(
    'mirroring a package missing from SQL mirrors all of its versions',
    fn: () async {
      await packageBackend.deletePackageFromSql('oxygen');
      expect(await sqlVersionsOf('oxygen'), isEmpty);

      final p = (await packageBackend.lookupPackage('oxygen'))!;
      await packageBackend.mirrorPackageToSql(p);

      final expected = await datastoreVersionsOf('oxygen');
      expect(expected.length, greaterThan(1));
      expect(await sqlVersionsOf('oxygen'), expected);
    },
  );

  testWithProfile(
    'backfill restores missing versions of an up-to-date package',
    fn: () async {
      await primaryDatabase.withRetry(
        (db) => db.packageVersions
            .where((v) => v.package.equalsValue('oxygen'))
            .delete()
            .execute(),
      );
      expect(await sqlVersionsOf('oxygen'), isEmpty);

      await packageBackend.backfillPackagesSqlFromDatastore();

      expect(
        await sqlVersionsOf('oxygen'),
        await datastoreVersionsOf('oxygen'),
      );
    },
  );

  testWithProfile(
    'backfill removes extra and restores flagged version rows',
    fn: () async {
      final expected = await datastoreVersionsOf('oxygen');
      final first = expected.first;
      await primaryDatabase.withRetry(
        (db) => db.packageVersions.delete('oxygen', first).execute(),
      );
      expect(await sqlVersionsOf('oxygen'), isNot(expected));

      await packageBackend.backfillPackagesSqlFromDatastore();
      expect(await sqlVersionsOf('oxygen'), expected);
      // a second run has nothing to do
      expect(await packageBackend.backfillPackagesSqlFromDatastore(), 0);
    },
  );
}
