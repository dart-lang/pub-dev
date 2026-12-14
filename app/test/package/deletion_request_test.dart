// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:convert';

import 'package:_pub_shared/data/admin_api.dart';
import 'package:_pub_shared/data/package_api.dart';
import 'package:clock/clock.dart';
import 'package:gcloud/service_scope.dart';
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

Future<R> _withRateLimits<R>(
  List<RateLimit> limits,
  FutureOr<R> Function() fn,
) async {
  final map = activeConfiguration.toJson();
  map['rateLimits'] = json.decode(json.encode(limits));
  final configuration = Configuration.fromJson(map);
  return await fork(() async {
        registerActiveConfiguration(configuration);
        return await fn();
      })
      as R;
}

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
            _wholePackageRequest(acknowledge: false),
          ),
          status: 400,
          code: 'InvalidInput',
        );

        expect(fakeEmailSender.sentMessages, isEmpty);
      },
    );

    testWithProfile(
      'creates request, escapes email HTML, notifies co-admin without reason, and blocks duplicates',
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
        expect(created.status, PackageDeletionRequestStatus.pending);

        // Free-text reason is not stored in SQL or in the audit log.
        final row = await primaryDatabase.withRetry(
          (db) => db.packageDeletionRequests.byKey(created.id).fetch(),
        );
        expect(row, isNotNull);
        expect(row!.snapshotVersions, ['1.0.0', '1.1.0']);
        expect(row.toString(), isNot(contains('secret-marker')));

        final auditPage = await auditBackend.listRecordsForPackage(
          'shared_pkg',
        );
        expect(auditPage.records.first.summary, contains(created.id));
        expect(
          auditPage.records.first.summary,
          isNot(contains('secret-marker')),
        );

        // Two emails: support@pub.dev (CC requester) and co-admin notice.
        expect(fakeEmailSender.sentMessages, hasLength(2));
        final supportEmail = fakeEmailSender.sentMessages.firstWhere(
          (m) => m.recipients.any((r) => r.email == 'support@pub.dev'),
        );
        expect(supportEmail.from.email, 'noreply@pub.dev');
        expect(supportEmail.localMessageId, created.id);
        expect(supportEmail.ccRecipients.map((e) => e.email), [
          adminAtPubDevEmail,
        ]);
        expect(supportEmail.replyTos, ['support@pub.dev']);
        expect(supportEmail.subject, contains('shared_pkg'));
        expect(supportEmail.subject, contains(created.id));
        expect(supportEmail.bodyText, contains('[package-deletion-request]'));
        expect(supportEmail.bodyText, isNot(contains('[content-moderation-')));
        expect(
          supportEmail.bodyText,
          contains('Other administrators notified: 1'),
        );
        expect(
          supportEmail.bodyHtml,
          contains('&lt;b&gt;secret-marker&lt;/b&gt;'),
        );
        expect(supportEmail.bodyHtml, contains('&amp;'));
        expect(supportEmail.bodyHtml, isNot(contains('<b>secret-marker</b>')));
        expect(supportEmail.bodyHtml, isNot(contains('<a href=')));

        final noticeEmail = fakeEmailSender.sentMessages.firstWhere(
          (m) => m.recipients.any((r) => r.email == userAtPubDevEmail),
        );
        expect(noticeEmail.recipients.map((e) => e.email), [userAtPubDevEmail]);
        expect(noticeEmail.bodyText, contains(created.id));
        expect(noticeEmail.bodyText, contains(adminAtPubDevEmail));
        expect(noticeEmail.bodyText, isNot(contains('secret-marker')));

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
        expect(withdrawn.status, PackageDeletionRequestStatus.withdrawn);
        expect(withdrawn.resolvedAt, isNotNull);

        expect(fakeEmailSender.sentMessages, hasLength(1));
        final withdrawEmail = fakeEmailSender.sentMessages.single;
        expect(withdrawEmail.inReplyToLocalMessageId, created.id);
        expect(withdrawEmail.recipients.single.email, 'support@pub.dev');
        expect(withdrawEmail.ccRecipients.single.email, userAtPubDevEmail);
        expect(withdrawEmail.bodyText, contains('[package-deletion-request]'));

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
        expect(second.status, PackageDeletionRequestStatus.pending);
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
        expect(created.status, PackageDeletionRequestStatus.pending);

        // Withdrawal stays committed even if the notification email fails.
        fakeEmailSender.failNextMessageCount = 1;
        final withdrawn = await admin.withdrawPackageDeletionRequest(
          'oxygen',
          created.id,
        );
        expect(withdrawn.status, PackageDeletionRequestStatus.withdrawn);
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

        // Wrong package and unexpected versions are rejected.
        await expectApiException(
          siteAdmin.adminInvokeAction(
            'package-deletion-request-fulfill',
            AdminInvokeActionArguments(
              arguments: {'request': created.id, 'package': 'neon'},
            ),
          ),
          status: 400,
          code: 'InvalidInput',
        );
        await expectApiException(
          siteAdmin.adminInvokeAction(
            'package-deletion-request-fulfill',
            AdminInvokeActionArguments(
              arguments: {
                'request': created.id,
                'package': 'oxygen',
                'versions': '1.0.0',
              },
            ),
          ),
          status: 400,
          code: 'InvalidInput',
        );

        final fulfilled = await siteAdmin.adminInvokeAction(
          'package-deletion-request-fulfill',
          AdminInvokeActionArguments(
            arguments: {'request': created.id, 'package': 'oxygen'},
          ),
        );
        await asyncQueue.ongoingProcessing;
        expect(
          (fulfilled.output['request'] as Map)['status'],
          PackageDeletionRequestStatus.fulfilled,
        );
        final pkg = await packageBackend.lookupPackageRow('oxygen');
        expect(pkg!.isAdminDeleted, isTrue);
        expect(pkg.adminDeletedAt, isNotNull);

        // Replay is rejected.
        await expectApiException(
          siteAdmin.adminInvokeAction(
            'package-deletion-request-fulfill',
            AdminInvokeActionArguments(
              arguments: {'request': created.id, 'package': 'oxygen'},
            ),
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
        await expectApiException(
          siteAdmin.adminInvokeAction(
            'package-deletion-request-fulfill',
            AdminInvokeActionArguments(
              arguments: {
                'request': created.id,
                'package': 'oxygen',
                'versions': '1.2.0',
              },
            ),
          ),
          status: 400,
          code: 'InvalidInput',
        );

        final fulfilled = await siteAdmin.adminInvokeAction(
          'package-deletion-request-fulfill',
          AdminInvokeActionArguments(
            arguments: {
              'request': created.id,
              'package': 'oxygen',
              'versions': '1.2.0, 2.0.0-dev',
            },
          ),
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
            AdminInvokeActionArguments(
              arguments: {'request': created.id, 'package': 'oxygen'},
            ),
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

        await expectApiException(
          siteAdmin.adminInvokeAction(
            'package-deletion-request-fulfill',
            AdminInvokeActionArguments(
              arguments: {'request': created.id, 'package': 'oxygen'},
            ),
          ),
          status: 409,
          code: 'RequestConflict',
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
        await expectApiException(
          siteAdmin.adminInvokeAction(
            'package-deletion-request-fulfill',
            AdminInvokeActionArguments(
              arguments: {'request': created.id, 'package': 'oxygen'},
            ),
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

        await expectApiException(
          siteAdmin.adminInvokeAction(
            'package-deletion-request-fulfill',
            AdminInvokeActionArguments(
              arguments: {'request': created.id, 'package': 'oxygen'},
            ),
          ),
          status: 409,
          code: 'RequestConflict',
        );
      },
    );

    testWithProfile(
      'blocks fulfillment when requester is removed from owning publisher',
      fn: () async {
        final admin = await createFakeAuthPubApiClient(
          email: adminAtPubDevEmail,
        );
        final created = await admin.createPackageDeletionRequest(
          'neon',
          _wholePackageRequest(),
        );
        final adminUser = await accountBackend.lookupUserByEmail(
          adminAtPubDevEmail,
        );
        final otherUser = await accountBackend.lookupUserByEmail(
          userAtPubDevEmail,
        );
        final now = clock.now().toUtc();
        await primaryDatabase.transactWithRetry((db) async {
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

        final siteAdmin = createPubApiClient(authToken: siteAdminToken);
        await expectApiException(
          siteAdmin.adminInvokeAction(
            'package-deletion-request-fulfill',
            AdminInvokeActionArguments(
              arguments: {'request': created.id, 'package': 'neon'},
            ),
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
        final rejected = await siteAdmin.adminInvokeAction(
          'package-deletion-request-reject',
          AdminInvokeActionArguments(
            arguments: {'request': created.id, 'package': 'oxygen'},
          ),
        );
        expect(
          (rejected.output['request'] as Map)['status'],
          PackageDeletionRequestStatus.rejected,
        );
        expect(
          (await packageBackend.lookupPackageRow('oxygen'))!.isAdminDeleted,
          isFalse,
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
          await db.packageDeletionRequests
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
        await expectApiException(
          siteAdmin.adminInvokeAction(
            'package-deletion-request-fulfill',
            AdminInvokeActionArguments(
              arguments: {'request': created.id, 'package': 'oxygen'},
            ),
          ),
          status: 409,
          code: 'RequestConflict',
        );

        // Expired pending request does not block a new request.
        final fresh = await admin.createPackageDeletionRequest(
          'oxygen',
          _wholePackageRequest(),
        );

        expect(await packageDeletionRequestBackend.deleteExpiredRequests(), 1);
        final remaining = await packageDeletionRequestBackend.listRequests(
          includeExpired: true,
        );
        expect(remaining.map((r) => r['id']), [fresh.id]);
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
          (db) => db.packageDeletionRequests.byKey(created.id).fetch(),
        );
        expect(merged!.requestedByUserId, targetUser.userId);
        expect(merged.resolvedBy, targetUser.userId);

        await packageDeletionRequestBackend.removeUser(targetUser.userId);
        final afterDelete = await primaryDatabase.withRetry(
          (db) => db.packageDeletionRequests.byKey(created.id).fetch(),
        );
        expect(afterDelete, isNull);
      },
    );
  });
}
