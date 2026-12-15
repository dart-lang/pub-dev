// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:convert';

import 'package:_pub_shared/data/admin_api.dart';
import 'package:_pub_shared/data/package_api.dart';
import 'package:clock/clock.dart';
import 'package:gcloud/service_scope.dart';
import 'package:pub_dev/account/agent.dart';
import 'package:pub_dev/account/backend.dart';
import 'package:pub_dev/admin/tools/user_merger.dart';
import 'package:pub_dev/audit/backend.dart';
import 'package:pub_dev/audit/models.dart';
import 'package:pub_dev/database/database.dart';
import 'package:pub_dev/database/schema.dart';
import 'package:pub_dev/fake/backend/fake_auth_provider.dart';
import 'package:pub_dev/fake/backend/fake_email_sender.dart';
import 'package:pub_dev/package/backend.dart';
import 'package:pub_dev/package/deletion_request_backend.dart';
import 'package:pub_dev/publisher/models.dart';
import 'package:pub_dev/service/async_queue/async_queue.dart';
import 'package:pub_dev/shared/configuration.dart';
import 'package:pub_dev/shared/exceptions.dart';
import 'package:pub_dev/tool/test_profile/models.dart';
import 'package:test/test.dart';
import 'package:typed_sql/typed_sql.dart' hide AuthenticationException;

import '../frontend/handlers/_utils.dart';
import '../shared/handlers_test_utils.dart';
import '../shared/test_models.dart';
import '../shared/test_services.dart';
import 'backend_test_utils.dart';

const _validReason = 'Published an internal test package by mistake today.';

CreatePackageDeletionRequest _wholePackageRequest({
  String reasonCategory = PackageDeletionReasonCategory.accidentalPublish,
  String reason = _validReason,
  bool acknowledge = true,
  List<String>? versions,
}) => CreatePackageDeletionRequest(
  scope: PackageDeletionScope.package,
  versions: versions,
  reasonCategory: reasonCategory,
  reason: reason,
  acknowledgePermanentBlock: acknowledge,
);

CreatePackageDeletionRequest _versionsRequest(
  List<String>? versions, {
  String reasonCategory = PackageDeletionReasonCategory.leakedSecret,
  String reason = _validReason,
  bool acknowledge = true,
}) => CreatePackageDeletionRequest(
  scope: PackageDeletionScope.versions,
  versions: versions,
  reasonCategory: reasonCategory,
  reason: reason,
  acknowledgePermanentBlock: acknowledge,
);

Future<R> _withConfiguration<R>(
  void Function(Map<String, dynamic> config) mutate,
  FutureOr<R> Function() fn,
) async {
  final map =
      json.decode(json.encode(activeConfiguration.toJson()))
          as Map<String, dynamic>;
  mutate(map);
  final configuration = Configuration.fromJson(map);
  return await fork(() async {
        registerActiveConfiguration(configuration);
        return await fn();
      })
      as R;
}

Future<R> _withRateLimits<R>(
  List<RateLimit> limits,
  FutureOr<R> Function() fn,
) => _withConfiguration(
  (map) => map['rateLimits'] = json.decode(json.encode(limits)),
  fn,
);

void main() {
  group('Package deletion request API', () {
    testWithProfile(
      'rejects unauthenticated, CLI token, non-admin, and missing package',
      fn: () async {
        final anon = createPubApiClient();
        await expectApiException(
          anon.createPackageDeletionRequest('oxygen', _wholePackageRequest()),
          status: 401,
          code: 'MissingAuthentication',
        );

        final cliClient = createPubApiClient(authToken: adminClientToken);
        await expectApiException(
          cliClient.createPackageDeletionRequest(
            'oxygen',
            _wholePackageRequest(),
          ),
          status: 401,
          code: 'MissingAuthentication',
        );

        final nonAdmin = await createFakeAuthPubApiClient(
          email: userAtPubDevEmail,
        );
        await expectApiException(
          nonAdmin.createPackageDeletionRequest(
            'oxygen',
            _wholePackageRequest(),
          ),
          status: 403,
          code: 'InsufficientPermissions',
        );

        final admin = await createFakeAuthPubApiClient(
          email: adminAtPubDevEmail,
        );
        await expectApiException(
          admin.createPackageDeletionRequest(
            'no_such_package',
            _wholePackageRequest(),
          ),
          status: 404,
          code: 'NotFound',
        );
        expect(fakeEmailSender.sentMessages, isEmpty);
      },
    );

    testWithProfile(
      'validates scope, versions, category, reason, and acknowledgment',
      fn: () async {
        final admin = await createFakeAuthPubApiClient(
          email: adminAtPubDevEmail,
        );

        await expectApiException(
          admin.createPackageDeletionRequest(
            'oxygen',
            CreatePackageDeletionRequest(
              scope: 'invalid',
              reasonCategory: PackageDeletionReasonCategory.other,
              reason: _validReason,
              acknowledgePermanentBlock: true,
            ),
          ),
          status: 400,
          code: 'InvalidInput',
        );

        await expectApiException(
          admin.createPackageDeletionRequest(
            'oxygen',
            _wholePackageRequest(versions: ['1.0.0']),
          ),
          status: 400,
          code: 'InvalidInput',
        );

        await expectApiException(
          admin.createPackageDeletionRequest('oxygen', _versionsRequest([])),
          status: 400,
          code: 'InvalidInput',
        );

        await expectApiException(
          admin.createPackageDeletionRequest(
            'oxygen',
            _versionsRequest([
              for (var i = 0; i <= maxVersionsPerDeletionRequest; i++) '1.0.$i',
            ]),
          ),
          status: 400,
          code: 'InvalidInput',
        );

        await expectApiException(
          admin.createPackageDeletionRequest(
            'oxygen',
            _versionsRequest(['1.0.0', '1.0.0']),
          ),
          status: 400,
          code: 'InvalidInput',
        );

        await expectApiException(
          admin.createPackageDeletionRequest(
            'oxygen',
            _versionsRequest(['not-a-version']),
          ),
          status: 400,
          code: 'InvalidInput',
        );

        await expectApiException(
          admin.createPackageDeletionRequest(
            'oxygen',
            _versionsRequest(['9.9.9']),
          ),
          status: 400,
          code: 'InvalidInput',
        );

        // Selecting all visible versions must be rejected in favor of whole-package.
        await expectApiException(
          admin.createPackageDeletionRequest(
            'oxygen',
            _versionsRequest(['1.0.0', '1.2.0', '2.0.0-dev']),
          ),
          status: 400,
          code: 'InvalidInput',
          message:
              'Cannot request deletion of all visible versions. '
              'Request deletion of the entire package instead.',
        );

        await expectApiException(
          admin.createPackageDeletionRequest(
            'oxygen',
            _wholePackageRequest(reasonCategory: 'unknown'),
          ),
          status: 400,
          code: 'InvalidInput',
        );

        await expectApiException(
          admin.createPackageDeletionRequest(
            'oxygen',
            _wholePackageRequest(reason: '   too short   '),
          ),
          status: 400,
          code: 'InvalidInput',
        );

        await expectApiException(
          admin.createPackageDeletionRequest(
            'oxygen',
            _wholePackageRequest(reason: 'a' * (maxDeletionReasonLength + 1)),
          ),
          status: 400,
          code: 'InvalidInput',
        );

        await expectApiException(
          admin.createPackageDeletionRequest(
            'oxygen',
            _wholePackageRequest(acknowledge: false),
          ),
          status: 400,
          code: 'InvalidInput',
        );

        expect(fakeEmailSender.sentMessages, isEmpty);
      },
    );

    testWithProfile(
      'creates request, escapes email HTML, CCs all admins, and blocks duplicates',
      testProfile: TestProfile(
        defaultUser: adminAtPubDevEmail,
        generatedPackages: [
          GeneratedTestPackage(
            name: 'shared_pkg',
            versions: [
              GeneratedTestVersion(version: '1.0.0'),
              GeneratedTestVersion(version: '1.1.0'),
            ],
          ),
        ],
        users: [
          TestUser(email: adminAtPubDevEmail, likes: []),
          TestUser(email: userAtPubDevEmail, likes: []),
        ],
      ),
      fn: () async {
        final adminUser = await accountBackend.lookupUserByEmail(
          adminAtPubDevEmail,
        );
        final coAdminUser = await accountBackend.lookupUserByEmail(
          userAtPubDevEmail,
        );
        await primaryDatabase.transactWithRetry((db) async {
          await packageBackend.setPackageUploaders(db, 'shared_pkg', [
            adminUser.userId,
            coAdminUser.userId,
          ]);
        });

        const reasonWithHtml =
            'Accidentally included <b>secret-marker</b> & <a href="https://example.com">link</a>.';
        final admin = await createFakeAuthPubApiClient(
          email: adminAtPubDevEmail,
        );
        final created = await admin.createPackageDeletionRequest(
          'shared_pkg',
          _wholePackageRequest(reason: reasonWithHtml),
        );

        expect(created.package, 'shared_pkg');
        expect(created.scope, PackageDeletionScope.package);
        expect(created.versions, isNull);
        expect(created.status, SupportRequestStatus.pending);

        // Free-text reason is not stored in SQL or in the audit log.
        final row = await primaryDatabase.withRetry(
          (db) => db.supportRequests.byKey(created.id).fetch(),
        );
        expect(row, isNotNull);
        expect(row!.kind, SupportRequestKind.packageDeletion);
        expect(row.subject, 'package:shared_pkg');
        expect(row.dataJson.value, {
          'scope': PackageDeletionScope.package,
          'snapshotVersions': ['1.0.0', '1.1.0'],
          'reasonCategory': PackageDeletionReasonCategory.accidentalPublish,
        });
        expect(row.toString(), isNot(contains('secret-marker')));

        final auditPage = await auditBackend.listRecordsForPackage(
          'shared_pkg',
        );
        expect(auditPage.records.first.summary, contains(created.id));
        expect(
          auditPage.records.first.summary,
          isNot(contains('secret-marker')),
        );

        // Single email to support@pub.dev CCing all package administrators.
        expect(fakeEmailSender.sentMessages, hasLength(1));
        final supportEmail = fakeEmailSender.sentMessages.single;
        expect(supportEmail.from.email, 'noreply@pub.dev');
        expect(supportEmail.recipients.map((e) => e.email), [
          'support@pub.dev',
        ]);
        expect(supportEmail.localMessageId, created.id);
        expect(supportEmail.ccRecipients.map((e) => e.email), [
          adminAtPubDevEmail,
          userAtPubDevEmail,
        ]);
        expect(supportEmail.replyTos, ['support@pub.dev']);
        expect(supportEmail.subject, contains('shared_pkg'));
        expect(supportEmail.subject, contains(created.id));
        expect(supportEmail.bodyText, contains('[package-deletion-request]'));
        expect(supportEmail.bodyText, isNot(contains('[content-moderation-')));
        expect(
          supportEmail.bodyText,
          contains('Other administrators copied: 1'),
        );
        expect(
          supportEmail.bodyHtml,
          contains('&lt;b&gt;secret-marker&lt;/b&gt;'),
        );
        expect(supportEmail.bodyHtml, contains('&amp;'));
        expect(supportEmail.bodyHtml, isNot(contains('<b>secret-marker</b>')));
        expect(supportEmail.bodyHtml, isNot(contains('<a href=')));

        // Duplicate pending request is rejected.
        await expectApiException(
          admin.createPackageDeletionRequest(
            'shared_pkg',
            _wholePackageRequest(),
          ),
          status: 409,
          code: 'RequestConflict',
        );

        // Admin page renders the pending request and withdraw button.
        final cookies = await acquireSessionCookies(userAtPubDevEmail);
        await expectHtmlResponse(
          await issueGet(
            '/packages/shared_pkg/admin',
            headers: {'cookie': cookies},
          ),
          present: [
            'Pending deletion request',
            created.id,
            'Withdraw deletion request',
          ],
          absent: ['-pkg-admin-deletion-submit-button'],
        );

        // Co-admin can withdraw the pending request.
        fakeEmailSender.sentMessages.clear();
        final coAdmin = await createFakeAuthPubApiClient(
          email: userAtPubDevEmail,
        );
        final withdrawn = await coAdmin.withdrawPackageDeletionRequest(
          'shared_pkg',
          created.id,
        );
        expect(withdrawn.status, SupportRequestStatus.withdrawn);
        expect(withdrawn.resolvedAt, isNotNull);

        expect(fakeEmailSender.sentMessages, hasLength(1));
        final withdrawEmail = fakeEmailSender.sentMessages.single;
        expect(withdrawEmail.inReplyToLocalMessageId, created.id);
        expect(withdrawEmail.recipients.single.email, 'support@pub.dev');
        expect(withdrawEmail.ccRecipients.map((e) => e.email), [
          userAtPubDevEmail,
          adminAtPubDevEmail,
        ]);
        expect(withdrawEmail.bodyText, contains('[package-deletion-request]'));
        final afterWithdrawAudit = await auditBackend.listRecordsForPackage(
          'shared_pkg',
        );
        expect(
          afterWithdrawAudit.records.first.summary,
          '`$userAtPubDevEmail` withdrew deletion request `${created.id}` '
          'for package `shared_pkg`.',
        );

        // Withdrawing again fails with 409.
        await expectApiException(
          coAdmin.withdrawPackageDeletionRequest('shared_pkg', created.id),
          status: 409,
          code: 'RequestConflict',
        );

        // A new request can be submitted after withdrawal.
        final second = await admin.createPackageDeletionRequest(
          'shared_pkg',
          _versionsRequest(['1.1.0']),
        );
        expect(second.status, SupportRequestStatus.pending);
        expect(second.versions, ['1.1.0']);
      },
    );

    testWithProfile(
      'rolls back pending request when support email fails, and keeps withdrawal when reply email fails',
      fn: () async {
        final admin = await createFakeAuthPubApiClient(
          email: adminAtPubDevEmail,
        );
        final beforeAudit = await auditBackend.listRecordsForPackage('oxygen');

        // Call the backend directly so the test API client's retry wrapper does
        // not automatically retry the failed send after rollback.
        fakeEmailSender.failNextMessageCount = 1;
        await withFakeAuthRequestContext(adminAtPubDevEmail, () async {
          await expectLater(
            packageDeletionRequestBackend.createRequest(
              'oxygen',
              _wholePackageRequest(),
            ),
            throwsA(isA<Exception>()),
          );
        });
        expect(fakeEmailSender.sentMessages, isEmpty);
        expect(
          await packageDeletionRequestBackend.lookupPendingRequestView(
            'oxygen',
          ),
          isNull,
        );
        final afterFailAudit = await auditBackend.listRecordsForPackage(
          'oxygen',
        );
        expect(afterFailAudit.records.length, beforeAudit.records.length);

        // Retry succeeds cleanly.
        final created = await admin.createPackageDeletionRequest(
          'oxygen',
          _wholePackageRequest(),
        );
        expect(created.status, SupportRequestStatus.pending);

        // Withdrawal stays committed even if the notification email fails.
        fakeEmailSender.failNextMessageCount = 1;
        final withdrawn = await admin.withdrawPackageDeletionRequest(
          'oxygen',
          created.id,
        );
        expect(withdrawn.status, SupportRequestStatus.withdrawn);
        expect(
          await packageDeletionRequestBackend.lookupPendingRequestView(
            'oxygen',
          ),
          isNull,
        );
      },
    );

    testWithProfile(
      'enforces configured rate limits on submit',
      fn: () async {
        await _withRateLimits(
          [
            RateLimit(
              operation: AuditLogRecordKind.packageDeletionRequested,
              scope: RateLimitScope.package,
              burst: 1,
            ),
          ],
          () async {
            final start = clock.now().toUtc();
            await withFakeAuthRequestContext(adminAtPubDevEmail, () async {
              final first = await withClock(
                Clock.fixed(start),
                () => packageDeletionRequestBackend.createRequest(
                  'oxygen',
                  _wholePackageRequest(),
                ),
              );
              await withClock(
                Clock.fixed(start.add(const Duration(seconds: 5))),
                () => packageDeletionRequestBackend.withdrawRequest(
                  'oxygen',
                  first.id,
                ),
              );
              // Advance past AuditBackend's 3-second recent-records cache.
              await withClock(
                Clock.fixed(start.add(const Duration(seconds: 10))),
                () => expectLater(
                  packageDeletionRequestBackend.createRequest(
                    'oxygen',
                    _wholePackageRequest(),
                  ),
                  throwsA(isA<RateLimitException>()),
                ),
              );
            });
          },
        );
      },
    );
    testWithProfile(
      'rejects unauthorized and invalid withdrawals',
      fn: () async {
        final admin = await createFakeAuthPubApiClient(
          email: adminAtPubDevEmail,
        );
        final created = await admin.createPackageDeletionRequest(
          'oxygen',
          _wholePackageRequest(),
        );
        fakeEmailSender.sentMessages.clear();

        final anon = createPubApiClient();
        await expectApiException(
          anon.withdrawPackageDeletionRequest('oxygen', created.id),
          status: 401,
          code: 'MissingAuthentication',
        );

        final cliClient = createPubApiClient(authToken: adminClientToken);
        await expectApiException(
          cliClient.withdrawPackageDeletionRequest('oxygen', created.id),
          status: 401,
          code: 'MissingAuthentication',
        );

        final nonAdmin = await createFakeAuthPubApiClient(
          email: userAtPubDevEmail,
        );
        await expectApiException(
          nonAdmin.withdrawPackageDeletionRequest('oxygen', created.id),
          status: 403,
          code: 'InsufficientPermissions',
        );

        await expectApiException(
          admin.withdrawPackageDeletionRequest('no_such_package', created.id),
          status: 404,
          code: 'NotFound',
        );

        // Valid request ID belonging to a different package the caller owns.
        await expectApiException(
          admin.withdrawPackageDeletionRequest('flutter_titanium', created.id),
          status: 404,
          code: 'NotFound',
        );

        await expectApiException(
          admin.withdrawPackageDeletionRequest('oxygen', 'no-such-request'),
          status: 404,
          code: 'NotFound',
        );

        await expectApiException(
          admin.withdrawPackageDeletionRequest('oxygen', 'x' * 65),
          status: 400,
          code: 'InvalidInput',
        );

        expect(fakeEmailSender.sentMessages, isEmpty);
        expect(
          (await packageDeletionRequestBackend.lookupPendingRequestView(
            'oxygen',
          ))?.request.id,
          created.id,
        );
      },
    );

    testWithProfile(
      'enforces user-scoped rate limit across packages',
      fn: () async {
        await _withRateLimits(
          [
            RateLimit(
              operation: AuditLogRecordKind.packageDeletionRequested,
              scope: RateLimitScope.user,
              burst: 1,
            ),
          ],
          () async {
            final start = clock.now().toUtc();
            await withFakeAuthRequestContext(adminAtPubDevEmail, () async {
              await withClock(
                Clock.fixed(start),
                () => packageDeletionRequestBackend.createRequest(
                  'oxygen',
                  _wholePackageRequest(),
                ),
              );
              // Advance past AuditBackend's 3-second recent-records cache.
              await withClock(
                Clock.fixed(start.add(const Duration(seconds: 5))),
                () => expectLater(
                  packageDeletionRequestBackend.createRequest(
                    'flutter_titanium',
                    _wholePackageRequest(),
                  ),
                  throwsA(isA<RateLimitException>()),
                ),
              );
            });
          },
        );
      },
    );

    testWithProfile(
      'allows only one of two concurrent deletion requests',
      fn: () async {
        await withFakeAuthRequestContext(adminAtPubDevEmail, () async {
          Future<Object> attempt() async {
            try {
              return await packageDeletionRequestBackend.createRequest(
                'oxygen',
                _wholePackageRequest(),
              );
            } on ConflictException catch (e) {
              return e;
            }
          }

          final results = await Future.wait([attempt(), attempt()]);
          expect(results.whereType<PackageDeletionRequestInfo>(), hasLength(1));
          expect(results.whereType<ConflictException>(), hasLength(1));
        });
        expect(fakeEmailSender.sentMessages, hasLength(1));
        expect(
          await packageDeletionRequestBackend.listRequests(),
          hasLength(1),
        );
      },
    );

    testWithProfile(
      'CCs valid deduplicated publisher admins and records publisher audit logs',
      testProfile: TestProfile(
        defaultUser: adminAtPubDevEmail,
        generatedPackages: [
          GeneratedTestPackage(
            name: 'pub_pkg',
            publisher: 'example.com',
            versions: [
              GeneratedTestVersion(version: '1.0.0'),
              GeneratedTestVersion(version: '1.1.0'),
              GeneratedTestVersion(version: '1.2.0'),
            ],
          ),
        ],
        users: [
          TestUser(email: adminAtPubDevEmail, likes: []),
          TestUser(email: userAtPubDevEmail, likes: []),
          TestUser(email: 'other@example.com', likes: []),
          TestUser(email: 'dup-user@example.com', likes: []),
          TestUser(email: 'dup-admin@example.com', likes: []),
          TestUser(email: 'bad-email@example.com', likes: []),
          TestUser(email: 'support-alias@example.com', likes: []),
        ],
      ),
      expectedLogMessages: [
        RegExp(
          r'SHOUT Deleting object from public bucket: ".*/api/archives/pub_pkg-1.1.0.tar.gz".',
        ),
      ],
      fn: () async {
        final user = await accountBackend.lookupUserByEmail(userAtPubDevEmail);
        final other = await accountBackend.lookupUserByEmail(
          'other@example.com',
        );
        final dupUser = await accountBackend.lookupUserByEmail(
          'dup-user@example.com',
        );
        final dupAdmin = await accountBackend.lookupUserByEmail(
          'dup-admin@example.com',
        );
        final badEmail = await accountBackend.lookupUserByEmail(
          'bad-email@example.com',
        );
        final supportAlias = await accountBackend.lookupUserByEmail(
          'support-alias@example.com',
        );
        final now = clock.now().toUtc();
        await primaryDatabase.transactWithRetry((db) async {
          Future<void> setEmail(String userId, String email) => db.users
              .byKey(userId)
              .update((_, set) => set(email: email.asExpr))
              .execute();

          // Case-variant active emails are rejected once the
          // `users_unique_active_email` index (in migrate_dry_run.dart) is
          // enforced; drop or replace these two rows when that migration lands.
          await setEmail(dupUser.userId, 'User@pub.dev');
          await setEmail(dupAdmin.userId, 'Admin@pub.dev');
          // Passes looksLikeEmail (for integrity checks) but fails isValidEmail.
          await setEmail(badEmail.userId, 'a,b@example.com');
          await setEmail(supportAlias.userId, 'support@pub.dev');

          for (final member in [
            user,
            other,
            dupUser,
            dupAdmin,
            badEmail,
            supportAlias,
          ]) {
            await db.publisherMembers
                .insertValue(
                  publisherId: 'example.com',
                  userId: member.userId,
                  createdAt: now,
                  updatedAt: now,
                  role: PublisherMemberRole.admin,
                )
                .execute();
          }
        });

        try {
          final admin = await createFakeAuthPubApiClient(
            email: adminAtPubDevEmail,
          );
          final r1 = await admin.createPackageDeletionRequest(
            'pub_pkg',
            _versionsRequest(['1.1.0']),
          );
          final submitEmail = fakeEmailSender.sentMessages.single;
          expect(submitEmail.ccRecipients.map((e) => e.email), [
            adminAtPubDevEmail,
            'User@pub.dev',
            'other@example.com',
          ]);
          expect(submitEmail.bodyText, contains('Publisher: example.com'));
          expect(
            submitEmail.bodyText,
            contains('Other administrators copied: 2'),
          );

          fakeEmailSender.sentMessages.clear();
          await admin.withdrawPackageDeletionRequest('pub_pkg', r1.id);
          final withdrawEmail = fakeEmailSender.sentMessages.single;
          expect(withdrawEmail.bodyText, contains('version(s): 1.1.0'));
          expect(withdrawEmail.ccRecipients.map((e) => e.email), [
            adminAtPubDevEmail,
            'User@pub.dev',
            'other@example.com',
          ]);

          final siteAdmin = createPubApiClient(authToken: siteAdminToken);
          final r2 = await admin.createPackageDeletionRequest(
            'pub_pkg',
            _versionsRequest(['1.1.0']),
          );
          await siteAdmin.adminInvokeAction(
            'package-deletion-request-reject',
            AdminInvokeActionArguments(arguments: {'request': r2.id}),
          );

          final r3 = await admin.createPackageDeletionRequest(
            'pub_pkg',
            _versionsRequest(['1.1.0']),
          );
          await siteAdmin.adminInvokeAction(
            'package-deletion-request-fulfill',
            AdminInvokeActionArguments(arguments: {'request': r3.id}),
          );
          await asyncQueue.ongoingProcessing;

          final pkgSummaries = (await auditBackend.listRecordsForPackage(
            'pub_pkg',
          )).records.map((r) => r.summary).toList();
          final pubSummaries = (await auditBackend.listRecordsForPublisher(
            'example.com',
          )).records.map((r) => r.summary).toList();
          final expectedSummaries = [
            '`$adminAtPubDevEmail` withdrew deletion request `${r1.id}` '
                'for package `pub_pkg` version `1.1.0`.',
            '`support@pub.dev` rejected deletion request `${r2.id}` '
                'for package `pub_pkg` version `1.1.0`.',
            '`support@pub.dev` fulfilled deletion request `${r3.id}` '
                'for package `pub_pkg` version `1.1.0`.',
          ];
          for (final summary in expectedSummaries) {
            expect(pkgSummaries, contains(summary));
            expect(pubSummaries, contains(summary));
          }
        } finally {
          // Restore distinct emails so the post-test
          // `users-unique-active-email` DDL dry-run check passes.
          await primaryDatabase.transactWithRetry((db) async {
            await db.users
                .byKey(dupUser.userId)
                .update((_, set) => set(email: 'dup-user@example.com'.asExpr))
                .execute();
            await db.users
                .byKey(dupAdmin.userId)
                .update((_, set) => set(email: 'dup-admin@example.com'.asExpr))
                .execute();
          });
        }
      },
    );

    testWithProfile(
      'renders single-version, older-than-48h, and >20-version admin page states',
      testProfile: TestProfile(
        defaultUser: adminAtPubDevEmail,
        generatedPackages: [
          GeneratedTestPackage(
            name: 'single_pkg',
            versions: [GeneratedTestVersion(version: '1.0.0')],
          ),
          GeneratedTestPackage(
            name: 'many_pkg',
            versions: [
              for (var i = 0; i < 22; i++)
                GeneratedTestVersion(version: '1.0.$i'),
            ],
          ),
        ],
      ),
      expectedLogMessages: [
        RegExp(
          r'SHOUT Deleting object from public bucket: ".*/api/archives/many_pkg-1.0.21.tar.gz".',
        ),
      ],
      fn: () async {
        final now = clock.now().toUtc();
        final old = now.subtract(const Duration(days: 10));
        final base = now.subtract(const Duration(days: 30));
        await primaryDatabase.transactWithRetry((db) async {
          await db.packages
              .byKey('single_pkg')
              .update(
                (_, set) => set(
                  createdAt: old.asExpr,
                  latestPublishedAt: old.asExpr,
                  latestPrereleasePublishedAt: old.asExpr,
                  latestPreviewPublishedAt: old.asExpr,
                ),
              )
              .execute();
          await db.packageVersions
              .byKey('single_pkg', '1.0.0')
              .update((_, set) => set(createdAt: old.asExpr))
              .execute();

          await db.packages
              .byKey('many_pkg')
              .update((_, set) => set(createdAt: base.asExpr))
              .execute();
          for (var i = 0; i < 21; i++) {
            final ts = base.add(Duration(days: i));
            await db.packageVersions
                .byKey('many_pkg', '1.0.$i')
                .update((_, set) => set(createdAt: ts.asExpr))
                .execute();
          }
        });

        // Hide 1.0.21 so 21 visible versions (1.0.0..1.0.20) remain.
        final siteAdmin = createPubApiClient(authToken: siteAdminToken);
        await siteAdmin.adminInvokeAction(
          'package-version-delete',
          AdminInvokeActionArguments(
            arguments: {
              'package': 'many_pkg',
              'version': '1.0.21',
              'state': 'true',
            },
          ),
        );
        await asyncQueue.ongoingProcessing;

        final loaded = await packageDeletionRequestBackend
            .loadAdminPageVersions('many_pkg');
        expect(loaded.totalVisibleCount, 21);
        expect(loaded.recentVersions, hasLength(maxListedDeletionVersions));
        expect(loaded.recentVersions.first.version, '1.0.20');
        expect(loaded.recentVersions.last.version, '1.0.1');
        expect(
          loaded.recentVersions.map((v) => v.version),
          isNot(anyOf(contains('1.0.21'), contains('1.0.0'))),
        );

        final cookies = await acquireSessionCookies(adminAtPubDevEmail);
        await expectHtmlResponse(
          await issueGet(
            '/packages/single_pkg/admin',
            headers: {'cookie': cookies},
          ),
          present: [
            'This package has only one visible version',
            '(older than 48 hours).',
          ],
          absent: [
            '-pkg-admin-deletion-scope-versions',
            '-pkg-admin-deletion-extra-versions',
          ],
        );

        final manyHtml = await expectHtmlResponse(
          await issueGet(
            '/packages/many_pkg/admin',
            headers: {'cookie': cookies},
          ),
          present: [
            'Showing the 20 most recently published of 21 visible versions.',
            '-pkg-admin-deletion-extra-versions',
            'older than 48h',
          ],
        );
        // Scope to the deletion section because listRetractableVersions does
        // not filter out admin-deleted versions in the retraction dropdown.
        final deletionSection = manyHtml.substring(
          manyHtml.indexOf('id="-pkg-admin-deletion-section"'),
        );
        expect(deletionSection, contains('value="1.0.20"'));
        expect(deletionSection, contains('value="1.0.1"'));
        expect(deletionSection, isNot(contains('value="1.0.21"')));
        expect(deletionSection, isNot(contains('value="1.0.0"')));

        // Hidden version is rejected; older visible version outside top 20 works.
        final admin = await createFakeAuthPubApiClient(
          email: adminAtPubDevEmail,
        );
        await expectApiException(
          admin.createPackageDeletionRequest(
            'many_pkg',
            _versionsRequest(['1.0.21']),
          ),
          status: 400,
          code: 'InvalidInput',
        );
        final created = await admin.createPackageDeletionRequest(
          'many_pkg',
          _versionsRequest(['1.0.0']),
        );
        final info = await siteAdmin.adminInvokeAction(
          'package-deletion-request-info',
          AdminInvokeActionArguments(arguments: {'request': created.id}),
        );
        final validation = info.output['validation'] as Map;
        expect(validation['packageWithin48HoursAtRequest'], isFalse);
        expect(
          ((validation['requestedVersions'] as List).single
              as Map)['within48HoursAtRequest'],
          isFalse,
        );
      },
    );
  });

  group('Package deletion request admin actions', () {
    testWithProfile(
      'list, info, and fulfill whole-package request',
      expectedLogMessages: [
        RegExp(
          r'SHOUT Deleting object from public bucket: ".*/api/archives/oxygen-1.0.0.tar.gz".',
        ),
        RegExp(
          r'SHOUT Deleting object from public bucket: ".*/api/archives/oxygen-1.2.0.tar.gz".',
        ),
        RegExp(
          r'SHOUT Deleting object from public bucket: ".*/api/archives/oxygen-2.0.0-dev.tar.gz".',
        ),
      ],
      fn: () async {
        final admin = await createFakeAuthPubApiClient(
          email: adminAtPubDevEmail,
        );
        final created = await admin.createPackageDeletionRequest(
          'oxygen',
          _wholePackageRequest(),
        );

        final siteAdmin = createPubApiClient(authToken: siteAdminToken);
        final listed = await siteAdmin.adminInvokeAction(
          'package-deletion-request-list',
          AdminInvokeActionArguments(arguments: {'status': 'pending'}),
        );
        final requests = listed.output['requests'] as List;
        expect(requests, hasLength(1));
        expect((requests.single as Map)['id'], created.id);

        final info = await siteAdmin.adminInvokeAction(
          'package-deletion-request-info',
          AdminInvokeActionArguments(arguments: {'request': created.id}),
        );
        final validation = info.output['validation'] as Map;
        expect(validation['canFulfill'], isTrue);
        expect(validation['blockingReasons'], isEmpty);
        expect(validation['requesterIsAdmin'], isTrue);
        expect(validation['packageWithin48HoursAtRequest'], isTrue);

        // Missing and unknown request IDs are rejected for info and fulfill.
        for (final action in [
          'package-deletion-request-info',
          'package-deletion-request-fulfill',
        ]) {
          await expectApiException(
            siteAdmin.adminInvokeAction(
              action,
              AdminInvokeActionArguments(arguments: {}),
            ),
            status: 400,
            code: 'InvalidInput',
          );
          await expectApiException(
            siteAdmin.adminInvokeAction(
              action,
              AdminInvokeActionArguments(
                arguments: {'request': 'no-such-request'},
              ),
            ),
            status: 404,
            code: 'NotFound',
          );
        }

        final fulfilled = await siteAdmin.adminInvokeAction(
          'package-deletion-request-fulfill',
          AdminInvokeActionArguments(arguments: {'request': created.id}),
        );
        await asyncQueue.ongoingProcessing;
        expect(
          (fulfilled.output['request'] as Map)['status'],
          SupportRequestStatus.fulfilled,
        );
        final pkg = await packageBackend.lookupPackageRow('oxygen');
        expect(pkg!.isAdminDeleted, isTrue);
        expect(pkg.adminDeletedAt, isNotNull);

        final audit = await auditBackend.listRecordsForPackage('oxygen');
        expect(
          audit.records.first.summary,
          '`support@pub.dev` fulfilled deletion request `${created.id}` '
          'for package `oxygen`.',
        );

        final afterInfo = await siteAdmin.adminInvokeAction(
          'package-deletion-request-info',
          AdminInvokeActionArguments(arguments: {'request': created.id}),
        );
        final afterValidation = afterInfo.output['validation'] as Map;
        expect(afterValidation['canFulfill'], isFalse);
        expect(
          afterValidation['blockingReasons'],
          containsAll([
            'Request status is "fulfilled", not "pending".',
            'Package "oxygen" is not visible.',
          ]),
        );

        // Replay is rejected.
        await expectApiException(
          siteAdmin.adminInvokeAction(
            'package-deletion-request-fulfill',
            AdminInvokeActionArguments(arguments: {'request': created.id}),
          ),
          status: 409,
          code: 'RequestConflict',
        );
      },
    );

    testWithProfile(
      'fulfills multi-version request and refreshes latestVersion',
      expectedLogMessages: [
        RegExp(
          r'SHOUT Deleting object from public bucket: ".*/api/archives/oxygen-1.2.0.tar.gz".',
        ),
        RegExp(
          r'SHOUT Deleting object from public bucket: ".*/api/archives/oxygen-2.0.0-dev.tar.gz".',
        ),
      ],
      fn: () async {
        final admin = await createFakeAuthPubApiClient(
          email: adminAtPubDevEmail,
        );
        final created = await admin.createPackageDeletionRequest(
          'oxygen',
          _versionsRequest(['2.0.0-dev', '1.2.0']),
        );
        expect(created.versions, ['1.2.0', '2.0.0-dev']);

        final siteAdmin = createPubApiClient(authToken: siteAdminToken);
        final fulfilled = await siteAdmin.adminInvokeAction(
          'package-deletion-request-fulfill',
          AdminInvokeActionArguments(arguments: {'request': created.id}),
        );
        await asyncQueue.ongoingProcessing;
        expect((fulfilled.output['deleted'] as Map)['versions'], [
          '1.2.0',
          '2.0.0-dev',
        ]);

        final pkg = (await packageBackend.lookupPackageRow('oxygen'))!;
        expect(pkg.isAdminDeleted, isFalse);
        expect(pkg.latestVersion, '1.0.0');
        expect(
          (await packageBackend.lookupPackageVersion(
            'oxygen',
            '1.2.0',
          ))!.isAdminDeleted,
          isTrue,
        );
        expect(
          (await packageBackend.lookupPackageVersion(
            'oxygen',
            '2.0.0-dev',
          ))!.isAdminDeleted,
          isTrue,
        );
        expect(
          (await packageBackend.lookupPackageVersion(
            'oxygen',
            '1.0.0',
          ))!.isAdminDeleted,
          isFalse,
        );
      },
    );

    testWithProfile(
      'blocks fulfillment when a new version is published after whole-package request',
      fn: () async {
        final admin = await createFakeAuthPubApiClient(
          email: adminAtPubDevEmail,
        );
        final created = await admin.createPackageDeletionRequest(
          'oxygen',
          _wholePackageRequest(),
        );

        final bytes = await packageArchiveBytes(
          pubspecContent: generatePubspecYaml('oxygen', '3.0.0'),
        );
        await createPubApiClient(
          authToken: adminClientToken,
        ).uploadPackageBytes(bytes);

        final siteAdmin = createPubApiClient(authToken: siteAdminToken);
        final info = await siteAdmin.adminInvokeAction(
          'package-deletion-request-info',
          AdminInvokeActionArguments(arguments: {'request': created.id}),
        );
        final validation = info.output['validation'] as Map;
        expect(validation['canFulfill'], isFalse);
        expect(validation['versionsAddedSinceRequest'], ['3.0.0']);

        await expectApiException(
          siteAdmin.adminInvokeAction(
            'package-deletion-request-fulfill',
            AdminInvokeActionArguments(arguments: {'request': created.id}),
          ),
          status: 409,
          code: 'RequestConflict',
        );
        expect(
          (await packageBackend.lookupPackageRow('oxygen'))!.isAdminDeleted,
          isFalse,
        );
      },
    );

    testWithProfile(
      'blocks fulfillment when version deletion would leave no visible versions',
      expectedLogMessages: [
        RegExp(
          r'SHOUT Deleting object from public bucket: ".*/api/archives/oxygen-1.0.0.tar.gz".',
        ),
      ],
      fn: () async {
        final admin = await createFakeAuthPubApiClient(
          email: adminAtPubDevEmail,
        );
        final created = await admin.createPackageDeletionRequest(
          'oxygen',
          _versionsRequest(['1.2.0', '2.0.0-dev']),
        );

        final siteAdmin = createPubApiClient(authToken: siteAdminToken);
        await siteAdmin.adminInvokeAction(
          'package-version-delete',
          AdminInvokeActionArguments(
            arguments: {
              'package': 'oxygen',
              'version': '1.0.0',
              'state': 'true',
            },
          ),
        );
        await asyncQueue.ongoingProcessing;

        final info = await siteAdmin.adminInvokeAction(
          'package-deletion-request-info',
          AdminInvokeActionArguments(arguments: {'request': created.id}),
        );
        final validation = info.output['validation'] as Map;
        expect(validation['canFulfill'], isFalse);
        expect(
          validation['blockingReasons'],
          contains(
            'Deleting the requested versions would leave no visible versions.',
          ),
        );

        await expectApiException(
          siteAdmin.adminInvokeAction(
            'package-deletion-request-fulfill',
            AdminInvokeActionArguments(arguments: {'request': created.id}),
          ),
          status: 409,
          code: 'RequestConflict',
        );
      },
    );

    testWithProfile(
      'blocks fulfillment and reports info when version or package is hidden',
      expectedLogMessages: [
        RegExp(
          r'SHOUT Deleting object from public bucket: ".*/api/archives/oxygen-1.2.0.tar.gz".',
        ),
        RegExp(
          r'SHOUT Deleting object from public bucket: ".*/api/archives/oxygen-1.0.0.tar.gz".',
        ),
        RegExp(
          r'SHOUT Deleting object from public bucket: ".*/api/archives/oxygen-2.0.0-dev.tar.gz".',
        ),
      ],
      fn: () async {
        final admin = await createFakeAuthPubApiClient(
          email: adminAtPubDevEmail,
        );
        final created = await admin.createPackageDeletionRequest(
          'oxygen',
          _versionsRequest(['1.2.0', '2.0.0-dev']),
        );

        final siteAdmin = createPubApiClient(authToken: siteAdminToken);
        await siteAdmin.adminInvokeAction(
          'package-version-delete',
          AdminInvokeActionArguments(
            arguments: {
              'package': 'oxygen',
              'version': '1.2.0',
              'state': 'true',
            },
          ),
        );
        await asyncQueue.ongoingProcessing;

        final versionInfo = await siteAdmin.adminInvokeAction(
          'package-deletion-request-info',
          AdminInvokeActionArguments(arguments: {'request': created.id}),
        );
        final versionValidation = versionInfo.output['validation'] as Map;
        expect(versionValidation['canFulfill'], isFalse);
        expect(
          versionValidation['blockingReasons'],
          contains('Requested versions are missing or not visible: 1.2.0.'),
        );
        expect(versionValidation['versionsRemovedSinceRequest'], ['1.2.0']);
        final requested = (versionValidation['requestedVersions'] as List)
            .cast<Map>();
        expect(requested.map((v) => (v['version'], v['isVisible'])), [
          ('1.2.0', false),
          ('2.0.0-dev', true),
        ]);
        expect(requested.last['within48HoursAtRequest'], isTrue);

        await expectApiException(
          siteAdmin.adminInvokeAction(
            'package-deletion-request-fulfill',
            AdminInvokeActionArguments(arguments: {'request': created.id}),
          ),
          status: 409,
          code: 'RequestConflict',
        );

        // Hide the entire package.
        await siteAdmin.adminInvokeAction(
          'package-delete',
          AdminInvokeActionArguments(
            arguments: {'package': 'oxygen', 'state': 'true'},
          ),
        );
        await asyncQueue.ongoingProcessing;

        final pkgInfo = await siteAdmin.adminInvokeAction(
          'package-deletion-request-info',
          AdminInvokeActionArguments(arguments: {'request': created.id}),
        );
        final pkgValidation = pkgInfo.output['validation'] as Map;
        expect(pkgValidation['canFulfill'], isFalse);
        expect(pkgValidation['packageIsVisible'], isFalse);
        expect(
          pkgValidation['blockingReasons'],
          contains('Package "oxygen" is not visible.'),
        );

        await expectApiException(
          siteAdmin.adminInvokeAction(
            'package-deletion-request-fulfill',
            AdminInvokeActionArguments(arguments: {'request': created.id}),
          ),
          status: 409,
          code: 'RequestConflict',
        );

        // Submitting or withdrawing against a hidden package is denied.
        await expectApiException(
          admin.createPackageDeletionRequest('oxygen', _wholePackageRequest()),
          status: 403,
          code: 'InsufficientPermissions',
        );
        await expectApiException(
          admin.withdrawPackageDeletionRequest('oxygen', created.id),
          status: 403,
          code: 'InsufficientPermissions',
        );
      },
    );

    testWithProfile(
      'requires removePackage permission for fulfill and reject',
      fn: () async {
        final admin = await createFakeAuthPubApiClient(
          email: adminAtPubDevEmail,
        );
        final created = await admin.createPackageDeletionRequest(
          'oxygen',
          _wholePackageRequest(),
        );

        const limitedEmail = 'limited@pub.dev';
        final token = createFakeServiceAccountToken(email: limitedEmail);
        final headers = {
          'authorization': 'Bearer $token',
          'content-type': 'application/json',
        };
        await _withConfiguration(
          (map) => map['admins'] = [
            {
              'oauthUserId': fakeOauthUserIdFromEmail(limitedEmail),
              'email': limitedEmail,
              'permissions': [AdminPermission.invokeAction.name],
            },
          ],
          () async {
            final listRs = await issueHttp(
              'POST',
              '/api/admin/actions/package-deletion-request-list',
              headers: headers,
              body: json.encode({'arguments': <String, String>{}}),
            );
            expect(listRs.statusCode, 200);

            final infoRs = await issueHttp(
              'POST',
              '/api/admin/actions/package-deletion-request-info',
              headers: headers,
              body: json.encode({
                'arguments': {'request': created.id},
              }),
            );
            expect(infoRs.statusCode, 200);

            for (final action in [
              'package-deletion-request-fulfill',
              'package-deletion-request-reject',
            ]) {
              final rs = await issueHttp(
                'POST',
                '/api/admin/actions/$action',
                headers: headers,
                body: json.encode({
                  'arguments': {'request': created.id},
                }),
              );
              expect(rs.statusCode, 403, reason: action);
              expect(
                await rs.readAsString(),
                contains('InsufficientPermissions'),
              );
            }
          },
        );

        expect(
          (await packageBackend.lookupPackageRow('oxygen'))!.isAdminDeleted,
          isFalse,
        );
        expect(
          (await packageDeletionRequestBackend.lookupPendingRequestView(
            'oxygen',
          ))?.request.id,
          created.id,
        );
      },
    );

    testWithProfile(
      'blocks fulfillment when requester loses admin access or is moderated',
      fn: () async {
        final admin = await createFakeAuthPubApiClient(
          email: adminAtPubDevEmail,
        );
        final created = await admin.createPackageDeletionRequest(
          'oxygen',
          _wholePackageRequest(),
        );

        final user = await accountBackend.lookupUserByEmail(userAtPubDevEmail);
        await primaryDatabase.transactWithRetry((db) async {
          await packageBackend.setPackageUploaders(db, 'oxygen', [user.userId]);
        });

        final siteAdmin = createPubApiClient(authToken: siteAdminToken);
        final nonAdminInfo = await siteAdmin.adminInvokeAction(
          'package-deletion-request-info',
          AdminInvokeActionArguments(arguments: {'request': created.id}),
        );
        expect(
          (nonAdminInfo.output['validation'] as Map)['blockingReasons'],
          contains('Requester is no longer an administrator of "oxygen".'),
        );
        await expectApiException(
          siteAdmin.adminInvokeAction(
            'package-deletion-request-fulfill',
            AdminInvokeActionArguments(arguments: {'request': created.id}),
          ),
          status: 409,
          code: 'RequestConflict',
        );

        // Restore uploader, then moderate the requester.
        final adminUser = await accountBackend.lookupUserByEmail(
          adminAtPubDevEmail,
        );
        await primaryDatabase.transactWithRetry((db) async {
          await packageBackend.setPackageUploaders(db, 'oxygen', [
            adminUser.userId,
          ]);
          await db.users
              .byKey(adminUser.userId)
              .update(
                (_, set) => set(
                  isModerated: true.asExpr,
                  moderatedAt: clock.now().toUtc().asExpr,
                ),
              )
              .execute();
        });

        final moderatedInfo = await siteAdmin.adminInvokeAction(
          'package-deletion-request-info',
          AdminInvokeActionArguments(arguments: {'request': created.id}),
        );
        expect(
          (moderatedInfo.output['validation'] as Map)['blockingReasons'],
          contains('Requester account is missing, deleted, or moderated.'),
        );
        await expectApiException(
          siteAdmin.adminInvokeAction(
            'package-deletion-request-fulfill',
            AdminInvokeActionArguments(arguments: {'request': created.id}),
          ),
          status: 409,
          code: 'RequestConflict',
        );
      },
    );

    testWithProfile(
      'blocks fulfillment when owning publisher is moderated or requester is removed',
      fn: () async {
        final admin = await createFakeAuthPubApiClient(
          email: adminAtPubDevEmail,
        );
        final created = await admin.createPackageDeletionRequest(
          'neon',
          _wholePackageRequest(),
        );
        final siteAdmin = createPubApiClient(authToken: siteAdminToken);
        final now = clock.now().toUtc();

        // Moderating the owning publisher blocks fulfillment and new requests.
        await primaryDatabase.transactWithRetry((db) async {
          await db.publishers
              .byKey('example.com')
              .update(
                (_, set) =>
                    set(isModerated: true.asExpr, moderatedAt: now.asExpr),
              )
              .execute();
        });
        await expectApiException(
          siteAdmin.adminInvokeAction(
            'package-deletion-request-fulfill',
            AdminInvokeActionArguments(arguments: {'request': created.id}),
          ),
          status: 409,
          code: 'RequestConflict',
        );
        await expectApiException(
          admin.createPackageDeletionRequest('neon', _wholePackageRequest()),
          status: 403,
          code: 'InsufficientPermissions',
        );

        // Restore publisher, then remove requester from membership.
        final adminUser = await accountBackend.lookupUserByEmail(
          adminAtPubDevEmail,
        );
        final otherUser = await accountBackend.lookupUserByEmail(
          userAtPubDevEmail,
        );
        await primaryDatabase.transactWithRetry((db) async {
          await db.publishers
              .byKey('example.com')
              .update(
                (_, set) => set(
                  isModerated: false.asExpr,
                  moderatedAt: (null as DateTime?).asExpr,
                ),
              )
              .execute();
          await db.publisherMembers
              .insertValue(
                publisherId: 'example.com',
                userId: otherUser.userId,
                createdAt: now,
                updatedAt: now,
                role: PublisherMemberRole.admin,
              )
              .execute();
          await db.publisherMembers
              .delete('example.com', adminUser.userId)
              .execute();
        });

        await expectApiException(
          siteAdmin.adminInvokeAction(
            'package-deletion-request-fulfill',
            AdminInvokeActionArguments(arguments: {'request': created.id}),
          ),
          status: 409,
          code: 'RequestConflict',
        );
      },
    );

    testWithProfile(
      'rejects pending request and allows a subsequent request',
      fn: () async {
        final admin = await createFakeAuthPubApiClient(
          email: adminAtPubDevEmail,
        );
        final created = await admin.createPackageDeletionRequest(
          'oxygen',
          _wholePackageRequest(),
        );

        final siteAdmin = createPubApiClient(authToken: siteAdminToken);
        await expectApiException(
          siteAdmin.adminInvokeAction(
            'package-deletion-request-reject',
            AdminInvokeActionArguments(arguments: {}),
          ),
          status: 400,
          code: 'InvalidInput',
        );
        await expectApiException(
          siteAdmin.adminInvokeAction(
            'package-deletion-request-reject',
            AdminInvokeActionArguments(
              arguments: {'request': 'no-such-request'},
            ),
          ),
          status: 404,
          code: 'NotFound',
        );

        final rejected = await siteAdmin.adminInvokeAction(
          'package-deletion-request-reject',
          AdminInvokeActionArguments(arguments: {'request': created.id}),
        );
        expect(
          (rejected.output['request'] as Map)['status'],
          SupportRequestStatus.rejected,
        );
        expect(
          (await packageBackend.lookupPackageRow('oxygen'))!.isAdminDeleted,
          isFalse,
        );
        final audit = await auditBackend.listRecordsForPackage('oxygen');
        expect(
          audit.records.first.summary,
          '`support@pub.dev` rejected deletion request `${created.id}` '
          'for package `oxygen`.',
        );

        // Rejecting an already-resolved request fails with 409.
        await expectApiException(
          siteAdmin.adminInvokeAction(
            'package-deletion-request-reject',
            AdminInvokeActionArguments(arguments: {'request': created.id}),
          ),
          status: 409,
          code: 'RequestConflict',
        );

        final next = await admin.createPackageDeletionRequest(
          'oxygen',
          _wholePackageRequest(),
        );
        expect(next.id, isNot(created.id));
      },
    );

    testWithProfile(
      'expires requests after TTL and cleans them up',
      fn: () async {
        final admin = await createFakeAuthPubApiClient(
          email: adminAtPubDevEmail,
        );
        final created = await admin.createPackageDeletionRequest(
          'oxygen',
          _wholePackageRequest(),
        );

        // Backdate the request past its TTL so it is expired at the current clock.
        final expiredAt = clock.now().toUtc().subtract(
          const Duration(hours: 1),
        );
        await primaryDatabase.transactWithRetry((db) async {
          await db.supportRequests
              .byKey(created.id)
              .update(
                (_, set) => set(
                  createdAt: expiredAt
                      .subtract(packageDeletionRequestTtl)
                      .asExpr,
                  expiresAt: expiredAt.asExpr,
                ),
              )
              .execute();
        });

        expect(
          await packageDeletionRequestBackend.lookupPendingRequestView(
            'oxygen',
          ),
          isNull,
        );
        expect(await packageDeletionRequestBackend.listRequests(), isEmpty);
        expect(
          await packageDeletionRequestBackend.listRequests(
            includeExpired: true,
          ),
          hasLength(1),
        );

        final siteAdmin = createPubApiClient(authToken: siteAdminToken);
        final other = await admin.createPackageDeletionRequest(
          'flutter_titanium',
          _wholePackageRequest(),
        );

        // list action filters: package, include-expired, and invalid values.
        final oxygenOnly = await siteAdmin.adminInvokeAction(
          'package-deletion-request-list',
          AdminInvokeActionArguments(
            arguments: {'package': 'oxygen', 'include-expired': 'false'},
          ),
        );
        expect(oxygenOnly.output['requests'], isEmpty);
        final oxygenWithExpired = await siteAdmin.adminInvokeAction(
          'package-deletion-request-list',
          AdminInvokeActionArguments(
            arguments: {'package': 'oxygen', 'include-expired': 'true'},
          ),
        );
        expect(
          (oxygenWithExpired.output['requests'] as List).map(
            (r) => (r as Map)['id'],
          ),
          [created.id],
        );
        await expectApiException(
          siteAdmin.adminInvokeAction(
            'package-deletion-request-list',
            AdminInvokeActionArguments(arguments: {'include-expired': 'maybe'}),
          ),
          status: 400,
          code: 'InvalidInput',
        );
        await expectApiException(
          siteAdmin.adminInvokeAction(
            'package-deletion-request-list',
            AdminInvokeActionArguments(arguments: {'status': 'bogus'}),
          ),
          status: 400,
          code: 'InvalidInput',
        );

        final expiredInfo = await siteAdmin.adminInvokeAction(
          'package-deletion-request-info',
          AdminInvokeActionArguments(arguments: {'request': created.id}),
        );
        expect(
          (expiredInfo.output['validation'] as Map)['blockingReasons'],
          contains('Request has expired.'),
        );

        await expectApiException(
          admin.withdrawPackageDeletionRequest('oxygen', created.id),
          status: 409,
          code: 'RequestConflict',
        );
        await expectApiException(
          siteAdmin.adminInvokeAction(
            'package-deletion-request-fulfill',
            AdminInvokeActionArguments(arguments: {'request': created.id}),
          ),
          status: 409,
          code: 'RequestConflict',
        );

        // Expired pending request does not block a new request.
        final fresh = await admin.createPackageDeletionRequest(
          'oxygen',
          _wholePackageRequest(),
        );

        // Operators can explicitly reject an expired pending request.
        final rejectedExpired = await siteAdmin.adminInvokeAction(
          'package-deletion-request-reject',
          AdminInvokeActionArguments(arguments: {'request': created.id}),
        );
        expect(
          (rejectedExpired.output['request'] as Map)['status'],
          SupportRequestStatus.rejected,
        );

        expect(await packageDeletionRequestBackend.deleteExpiredRequests(), 1);
        final remaining = await packageDeletionRequestBackend.listRequests(
          includeExpired: true,
        );
        expect(
          remaining.map((r) => r['id']),
          unorderedEquals([fresh.id, other.id]),
        );
      },
    );

    testWithProfile(
      'updates user references on merge and removes them on user deletion',
      fn: () async {
        final adminClient = await createFakeAuthPubApiClient(
          email: adminAtPubDevEmail,
        );
        final created = await adminClient.createPackageDeletionRequest(
          'oxygen',
          _wholePackageRequest(),
        );
        await adminClient.withdrawPackageDeletionRequest('oxygen', created.id);

        final adminUser = await accountBackend.lookupUserByEmail(
          adminAtPubDevEmail,
        );
        final targetUser = await accountBackend.lookupUserByEmail(
          userAtPubDevEmail,
        );
        await UserMerger(
          concurrency: 2,
        ).mergeUser(adminUser.userId, targetUser.userId);

        final merged = await primaryDatabase.withRetry(
          (db) => db.supportRequests.byKey(created.id).fetch(),
        );
        expect(merged!.requestedByUserId, targetUser.userId);
        expect(merged.resolvedBy, targetUser.userId);

        await packageDeletionRequestBackend.removeUser(targetUser.userId);
        final afterDelete = await primaryDatabase.withRetry(
          (db) => db.supportRequests.byKey(created.id).fetch(),
        );
        expect(afterDelete, isNull);
      },
    );

    testWithProfile(
      'adminRemoveUser deletes own requests and clears resolvedBy on others',
      fn: () async {
        final adminUser = await accountBackend.lookupUserByEmail(
          adminAtPubDevEmail,
        );
        final coAdminUser = await accountBackend.lookupUserByEmail(
          userAtPubDevEmail,
        );
        await primaryDatabase.transactWithRetry((db) async {
          await packageBackend.setPackageUploaders(db, 'oxygen', [
            adminUser.userId,
            coAdminUser.userId,
          ]);
        });

        final adminClient = await createFakeAuthPubApiClient(
          email: adminAtPubDevEmail,
        );
        final coAdminClient = await createFakeAuthPubApiClient(
          email: userAtPubDevEmail,
        );

        final otherUsersRequest = await adminClient
            .createPackageDeletionRequest('oxygen', _wholePackageRequest());
        await coAdminClient.withdrawPackageDeletionRequest(
          'oxygen',
          otherUsersRequest.id,
        );
        final ownRequest = await coAdminClient.createPackageDeletionRequest(
          'oxygen',
          _wholePackageRequest(),
        );

        final siteAdmin = createPubApiClient(authToken: siteAdminToken);
        await siteAdmin.adminRemoveUser(coAdminUser.userId);

        final ownAfter = await primaryDatabase.withRetry(
          (db) => db.supportRequests.byKey(ownRequest.id).fetch(),
        );
        expect(ownAfter, isNull);

        final otherAfter = await primaryDatabase.withRetry(
          (db) => db.supportRequests.byKey(otherUsersRequest.id).fetch(),
        );
        expect(otherAfter, isNotNull);
        expect(otherAfter!.requestedByUserId, adminUser.userId);
        expect(otherAfter.status, SupportRequestStatus.withdrawn);
        expect(otherAfter.resolvedBy, isNull);
      },
    );

    test('PackageDeletionRequestData validates payload shape and scope', () {
      final whole = PackageDeletionRequestData(
        versions: null,
        snapshotVersions: ['1.0.0', '1.1.0'],
        reasonCategory: PackageDeletionReasonCategory.accidentalPublish,
      );
      expect(whole.isWholePackage, isTrue);
      final wholeJson = whole.toJson();
      expect(wholeJson, {
        'scope': PackageDeletionScope.package,
        'snapshotVersions': ['1.0.0', '1.1.0'],
        'reasonCategory': PackageDeletionReasonCategory.accidentalPublish,
      });
      final wholeDecoded = PackageDeletionRequestData.fromJson(wholeJson);
      expect(wholeDecoded.versions, isNull);
      expect(wholeDecoded.snapshotVersions, ['1.0.0', '1.1.0']);
      expect(
        wholeDecoded.reasonCategory,
        PackageDeletionReasonCategory.accidentalPublish,
      );

      final scoped = PackageDeletionRequestData(
        versions: ['1.0.0'],
        snapshotVersions: ['1.0.0', '1.1.0'],
        reasonCategory: PackageDeletionReasonCategory.leakedSecret,
      );
      expect(scoped.isWholePackage, isFalse);
      final scopedDecoded = PackageDeletionRequestData.fromJson(
        scoped.toJson(),
      );
      expect(scopedDecoded.versions, ['1.0.0']);
      expect(
        () => scopedDecoded.versions!.add('2.0.0'),
        throwsUnsupportedError,
      );
      expect(
        () => scopedDecoded.snapshotVersions.add('2.0.0'),
        throwsUnsupportedError,
      );

      final invalidPayloads = <Object?>[
        null,
        ['not', 'a', 'map'],
        // Missing scope must fail closed rather than implying whole-package.
        {
          'snapshotVersions': ['1.0.0'],
          'reasonCategory': 'other',
        },
        {
          'scope': 'unknown',
          'snapshotVersions': ['1.0.0'],
          'reasonCategory': 'other',
        },
        {
          'scope': 'package',
          'versions': ['1.0.0'],
          'snapshotVersions': ['1.0.0', '1.1.0'],
          'reasonCategory': 'other',
        },
        {
          'scope': 'versions',
          'snapshotVersions': ['1.0.0', '1.1.0'],
          'reasonCategory': 'other',
        },
        {
          'scope': 'versions',
          'versions': <String>[],
          'snapshotVersions': ['1.0.0', '1.1.0'],
          'reasonCategory': 'other',
        },
        {
          'scope': 'versions',
          'versions': [1],
          'snapshotVersions': ['1.0.0', '1.1.0'],
          'reasonCategory': 'other',
        },
        {
          'scope': 'package',
          'snapshotVersions': [1],
          'reasonCategory': 'other',
        },
        {
          'scope': 'package',
          'snapshotVersions': ['1.0.0'],
          'reasonCategory': 42,
        },
      ];
      for (final payload in invalidPayloads) {
        expect(
          () => PackageDeletionRequestData.fromJson(payload),
          throwsFormatException,
          reason: 'Expected FormatException for $payload',
        );
      }
    });

    testWithProfile(
      'isolates other support request kinds while sharing lifecycle cleanup',
      fn: () async {
        final adminUser = await accountBackend.lookupUserByEmail(
          adminAtPubDevEmail,
        );
        final otherUser = await accountBackend.lookupUserByEmail(
          userAtPubDevEmail,
        );
        final now = clock.now().toUtc();
        const otherKind = 'package-version-retraction';

        await primaryDatabase.transactWithRetry((db) async {
          await db.supportRequests
              .insertValue(
                id: 'retraction-pending',
                kind: otherKind,
                subject: 'package:oxygen',
                requestedByUserId: adminUser.userId,
                dataJson: JsonValue({
                  'versions': ['1.0.0'],
                }),
                status: SupportRequestStatus.pending,
                createdAt: now,
                resolvedAt: null,
                resolvedBy: null,
                expiresAt: now.add(packageDeletionRequestTtl),
              )
              .execute();
          await db.supportRequests
              .insertValue(
                id: 'retraction-withdrawn',
                kind: otherKind,
                subject: 'package:oxygen',
                requestedByUserId: otherUser.userId,
                dataJson: JsonValue({
                  'versions': ['1.0.0'],
                }),
                status: SupportRequestStatus.withdrawn,
                createdAt: now,
                resolvedAt: now,
                resolvedBy: adminUser.userId,
                expiresAt: now.add(packageDeletionRequestTtl),
              )
              .execute();
          await db.supportRequests
              .insertValue(
                id: 'retraction-expired',
                kind: otherKind,
                subject: 'package:oxygen',
                requestedByUserId: adminUser.userId,
                dataJson: JsonValue({
                  'versions': ['1.0.0'],
                }),
                status: SupportRequestStatus.pending,
                createdAt: now.subtract(packageDeletionRequestTtl),
                resolvedAt: null,
                resolvedBy: null,
                expiresAt: now.subtract(const Duration(hours: 1)),
              )
              .execute();
        });

        expect(
          await packageDeletionRequestBackend.lookupPendingRequestView(
            'oxygen',
          ),
          isNull,
        );
        expect(
          await packageDeletionRequestBackend.listRequests(
            includeExpired: true,
          ),
          isEmpty,
        );

        final adminClient = await createFakeAuthPubApiClient(
          email: adminAtPubDevEmail,
        );
        final siteAdmin = createPubApiClient(authToken: siteAdminToken);
        await expectApiException(
          adminClient.withdrawPackageDeletionRequest(
            'oxygen',
            'retraction-pending',
          ),
          status: 404,
          code: 'NotFound',
        );
        for (final action in [
          'package-deletion-request-info',
          'package-deletion-request-fulfill',
          'package-deletion-request-reject',
        ]) {
          await expectApiException(
            siteAdmin.adminInvokeAction(
              action,
              AdminInvokeActionArguments(
                arguments: {'request': 'retraction-pending'},
              ),
            ),
            status: 404,
            code: 'NotFound',
          );
        }

        final untouched = await primaryDatabase.withRetry(
          (db) => db.supportRequests.byKey('retraction-pending').fetch(),
        );
        expect(untouched!.status, SupportRequestStatus.pending);
        expect(
          (await packageBackend.lookupPackageRow('oxygen'))!.isVisible,
          isTrue,
        );

        // A pending request of another kind does not block a deletion request.
        final deletion = await adminClient.createPackageDeletionRequest(
          'oxygen',
          _wholePackageRequest(),
        );
        final listed = await packageDeletionRequestBackend.listRequests(
          includeExpired: true,
        );
        expect(listed.map((r) => r['id']), [deletion.id]);

        // Expiry cleanup, user merge, and user removal apply across all kinds.
        expect(await packageDeletionRequestBackend.deleteExpiredRequests(), 1);
        expect(
          await primaryDatabase.withRetry(
            (db) => db.supportRequests.byKey('retraction-expired').fetch(),
          ),
          isNull,
        );

        const mergedUserId = '00000000-0000-4000-8000-000000000099';
        await packageDeletionRequestBackend.replaceUserId(
          adminUser.userId,
          mergedUserId,
        );
        final mergedPending = await primaryDatabase.withRetry(
          (db) => db.supportRequests.byKey('retraction-pending').fetch(),
        );
        final mergedWithdrawn = await primaryDatabase.withRetry(
          (db) => db.supportRequests.byKey('retraction-withdrawn').fetch(),
        );
        expect(mergedPending!.requestedByUserId, mergedUserId);
        expect(mergedWithdrawn!.requestedByUserId, otherUser.userId);
        expect(mergedWithdrawn.resolvedBy, mergedUserId);

        await packageDeletionRequestBackend.removeUser(mergedUserId);
        expect(
          await primaryDatabase.withRetry(
            (db) => db.supportRequests.byKey('retraction-pending').fetch(),
          ),
          isNull,
        );
        expect(
          await primaryDatabase.withRetry(
            (db) => db.supportRequests.byKey(deletion.id).fetch(),
          ),
          isNull,
        );
        final scrubbedWithdrawn = await primaryDatabase.withRetry(
          (db) => db.supportRequests.byKey('retraction-withdrawn').fetch(),
        );
        expect(scrubbedWithdrawn!.requestedByUserId, otherUser.userId);
        expect(scrubbedWithdrawn.resolvedBy, isNull);

        // Malformed package-deletion rows fail closed without mutating packages.
        await primaryDatabase.transactWithRetry((db) async {
          for (final (id, subject, data) in [
            (
              'bad-subject',
              'publisher:example.com',
              {
                'scope': 'package',
                'snapshotVersions': ['1.0.0'],
                'reasonCategory': 'other',
              },
            ),
            (
              'empty-subject',
              'package:',
              {
                'scope': 'package',
                'snapshotVersions': ['1.0.0'],
                'reasonCategory': 'other',
              },
            ),
            (
              'missing-scope',
              'package:oxygen',
              {
                'snapshotVersions': ['1.0.0'],
                'reasonCategory': 'other',
              },
            ),
          ]) {
            await db.supportRequests
                .insertValue(
                  id: id,
                  kind: SupportRequestKind.packageDeletion,
                  subject: subject,
                  requestedByUserId: adminUser.userId,
                  dataJson: JsonValue(data),
                  status: SupportRequestStatus.pending,
                  createdAt: now,
                  resolvedAt: null,
                  resolvedBy: null,
                  expiresAt: now.add(packageDeletionRequestTtl),
                )
                .execute();
          }
        });
        await expectLater(
          packageDeletionRequestBackend.getRequestInfo('bad-subject'),
          throwsStateError,
        );
        await expectLater(
          packageDeletionRequestBackend.getRequestInfo('empty-subject'),
          throwsStateError,
        );
        await expectLater(
          packageDeletionRequestBackend.fulfillRequest(
            requestId: 'missing-scope',
            admin: SupportAgent(),
          ),
          throwsStateError,
        );
        expect(
          (await packageBackend.lookupPackageRow('oxygen'))!.isVisible,
          isTrue,
        );
      },
    );
  });
}
