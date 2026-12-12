// Copyright (c) 2024, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:_pub_shared/data/account_api.dart';
import 'package:clock/clock.dart';
import 'package:pub_dev/admin/backend.dart';
import 'package:pub_dev/admin/models.dart';
import 'package:pub_dev/database/database.dart';
import 'package:pub_dev/database/schema.dart' hide ModerationActionLog;
import 'package:pub_dev/fake/backend/fake_auth_provider.dart';
import 'package:pub_dev/fake/backend/fake_email_sender.dart';
import 'package:pub_dev/frontend/request_context.dart';
import 'package:test/test.dart';
import 'package:ulid/ulid.dart';

import '../../shared/handlers_test_utils.dart';
import '../../shared/test_services.dart';
import '_utils.dart';

void main() {
  group('Report handlers test', () {
    testWithProfile(
      'page does not require authentication',
      fn: () async {
        await expectHtmlResponse(
          await issueGet('/report?subject=package:oxygen'),
          present: [
            'Please describe the issue you want to report:',
            'Contact information',
          ],
        );
      },
    );

    testWithProfile(
      'page works with signed-in session',
      fn: () async {
        final cookies = await acquireSessionCookies('user@pub.dev');
        await expectHtmlResponse(
          await issueGet(
            '/report?subject=package:oxygen',
            headers: {'cookie': cookies},
          ),
          present: ['Please describe the issue you want to report:'],
          absent: ['Contact information'],
        );
      },
    );

    testWithProfile(
      'page with missing subject',
      fn: () async {
        await expectHtmlResponse(
          await issueGet('/report'),
          present: ['&quot;subject&quot; cannot be `null`'],
          absent: ['Please describe the issue you want to report:'],
          status: 400,
        );
      },
    );

    testWithProfile(
      'page with bad subject',
      fn: () async {
        await expectHtmlResponse(
          await issueGet('/report?subject=x'),
          present: ['Invalid &quot;subject&quot; parameter.'],
          absent: ['Please describe the issue you want to report:'],
          status: 400,
        );
      },
    );

    testWithProfile(
      'page with too long package',
      fn: () async {
        final name = 'abc' * 64;
        await expectHtmlResponse(
          await issueGet('/report?subject=$name'),
          present: ['Invalid '],
          absent: ['Please describe the issue you want to report:'],
          status: 400,
        );
      },
    );

    testWithProfile(
      'page with package version subject',
      fn: () async {
        await expectHtmlResponse(
          await issueGet('/report?subject=package-version:oxygen/1.0.0'),
          present: [
            'Please describe the issue you want to report:',
            'oxygen/1.0.0',
          ],
        );
      },
    );
  });

  group('Report API test', () {
    testWithProfile(
      'unauthenticated email missing',
      fn: () async {
        await withRetryPubApiClient((client) async {
          await expectApiException(
            client.postReport(ReportForm(message: 'Problem.')),
            status: 400,
            code: 'InvalidInput',
            message: 'Email is invalid or missing.',
          );
          expect(fakeEmailSender.sentMessages, isEmpty);
        });
      },
    );

    testWithProfile(
      'authenticated email must be absent',
      fn: () async {
        await withFakeAuthRequestContext('user@pub.dev', () async {
          final sessionId = requestContext.sessionData?.sessionId;
          final csrfToken = requestContext.csrfToken;
          await withRetryPubApiClient(
            sessionId: sessionId,
            csrfToken: csrfToken,
            (client) async {
              await expectApiException(
                client.postReport(
                  ReportForm(email: 'any@pub.dev', message: 'Problem.'),
                ),
                status: 400,
                code: 'InvalidInput',
                message: '\"email\" must be `null`',
              );
              expect(fakeEmailSender.sentMessages, isEmpty);
            },
          );
        });
      },
    );

    testWithProfile(
      'subject missing',
      fn: () async {
        await withRetryPubApiClient((client) async {
          await expectApiException(
            client.postReport(
              ReportForm(
                email: 'user@pub.dev',
                message: 'Huston, we have a problem.',
              ),
            ),
            status: 400,
            code: 'InvalidInput',
            message: '\"subject\" cannot be `null`',
          );
          expect(fakeEmailSender.sentMessages, isEmpty);
        });
      },
    );

    testWithProfile(
      'subject is invalid',
      fn: () async {
        await withRetryPubApiClient((client) async {
          await expectApiException(
            client.postReport(
              ReportForm(
                email: 'user@pub.dev',
                subject: 'x',
                message: 'Huston, we have a problem.',
              ),
            ),
            status: 400,
            code: 'InvalidInput',
            message: 'Invalid subject.',
          );
          expect(fakeEmailSender.sentMessages, isEmpty);
        });
      },
    );

    testWithProfile(
      'package missing',
      fn: () async {
        await withRetryPubApiClient((client) async {
          await expectApiException(
            client.postReport(
              ReportForm(
                email: 'user@pub.dev',
                subject: 'package:x',
                message: 'Huston, we have a problem.',
              ),
            ),
            status: 404,
            code: 'NotFound',
            message: 'Package \"x\" does not exist.',
          );
          expect(fakeEmailSender.sentMessages, isEmpty);
        });
      },
    );

    testWithProfile(
      'version missing',
      fn: () async {
        await withRetryPubApiClient((client) async {
          await expectApiException(
            client.postReport(
              ReportForm(
                email: 'user@pub.dev',
                subject: 'package-version:oxygen/4.0.0',
                message: 'Huston, we have a problem.',
              ),
            ),
            status: 404,
            code: 'NotFound',
            message: 'Package version \"oxygen/4.0.0\" does not exist.',
          );
          expect(fakeEmailSender.sentMessages, isEmpty);
        });
      },
    );

    testWithProfile(
      'publisher missing',
      fn: () async {
        await withRetryPubApiClient((client) async {
          await expectApiException(
            client.postReport(
              ReportForm(
                email: 'user@pub.dev',
                subject: 'publisher:unknown-domain.com',
                message: 'Huston, we have a problem.',
              ),
            ),
            status: 404,
            code: 'NotFound',
            message: 'Publisher \"unknown-domain.com\" does not exist.',
          );
          expect(fakeEmailSender.sentMessages, isEmpty);
        });
      },
    );

    testWithProfile(
      'too short message',
      fn: () async {
        await withFakeAuthRequestContext('user@pub.dev', () async {
          final sessionId = requestContext.sessionData?.sessionId;
          final csrfToken = requestContext.csrfToken;
          await withRetryPubApiClient(
            sessionId: sessionId,
            csrfToken: csrfToken,
            (client) async {
              await expectApiException(
                client.postReport(
                  ReportForm(subject: 'package:oxygen', message: 'Problem.'),
                ),
                status: 400,
                code: 'InvalidInput',
                message: '\"message\" must be longer than 20 characters',
              );
              expect(fakeEmailSender.sentMessages, isEmpty);
            },
          );
        });
      },
    );

    testWithProfile(
      'unauthenticated report success',
      fn: () async {
        await withRetryPubApiClient((client) async {
          final msg = await client.postReport(
            ReportForm(
              email: 'user2@pub.dev',
              subject: 'package:oxygen',
              message: 'Huston, we have a problem.',
            ),
          );

          expect(msg.message, 'The report was submitted successfully.');
          expect(fakeEmailSender.sentMessages, hasLength(1));
          final email = fakeEmailSender.sentMessages.single;
          expect(email.from.email, 'noreply@pub.dev');
          expect(email.recipients.single.email, 'support@pub.dev');
          expect(email.ccRecipients.single.email, 'user2@pub.dev');
          expect(email.bodyText, contains('[content-moderation-request]'));
          expect(
            email.bodyText,
            isNot(contains('[content-moderation-appeal]')),
          );

          final mc =
              (await adminBackend.fetchModerationCasesWithLogs()).single.$1;
          expect(mc.kind, 'notification');
          expect(mc.subject, 'package:oxygen');
          expect(mc.reporterEmail, 'user2@pub.dev');
        });
      },
    );

    testWithProfile(
      'authenticated report success',
      fn: () async {
        await withFakeAuthRequestContext('user@pub.dev', () async {
          final sessionId = requestContext.sessionData?.sessionId;
          final csrfToken = requestContext.csrfToken;
          await withRetryPubApiClient(
            sessionId: sessionId,
            csrfToken: csrfToken,
            (client) async {
              final msg = await client.postReport(
                ReportForm(
                  message: 'Huston, we have a problem.',
                  subject: 'package:oxygen',
                ),
              );
              expect(msg.message, 'The report was submitted successfully.');
              expect(fakeEmailSender.sentMessages, hasLength(1));
              final email = fakeEmailSender.sentMessages.single;
              expect(email.bodyText, contains('Subject: package:oxygen'));
              expect(email.bodyText, contains('[content-moderation-request]'));
              expect(
                email.bodyText,
                isNot(contains('[content-moderation-appeal]')),
              );
              expect(email.from.email, 'noreply@pub.dev');
              expect(email.recipients.single.email, 'support@pub.dev');
              expect(email.ccRecipients.single.email, 'user@pub.dev');

              final mc =
                  (await adminBackend.fetchModerationCasesWithLogs()).single.$1;
              expect(mc.subject, 'package:oxygen');
              expect(mc.reporterEmail, 'user@pub.dev');
            },
          );
        });
      },
    );
  });

  group('Appeal API test', () {
    Future<void> _prepareApplied({String? logSubject, String? status}) async {
      final now = clock.now().toUtc();
      final effectiveStatus = status ?? ModerationStatus.moderationApplied;
      await primaryDatabase.transactWithRetry((db) async {
        await db.moderationCases
            .insertValue(
              caseId: 'case/1',
              reporterEmail: 'somebody@pub.dev',
              openedAt: now,
              resolvedAt: effectiveStatus == ModerationStatus.pending
                  ? null
                  : now,
              source: ModerationSource.externalNotification,
              kind: ModerationKind.notification,
              subject: 'package:oxygen',
              url: 'https://pub.dev/packages/oxygen/example',
              isSubjectOwner: false,
              status: effectiveStatus,
              grounds: effectiveStatus == ModerationStatus.pending
                  ? null
                  : ModerationGrounds.policy,
              violation: effectiveStatus == ModerationStatus.pending
                  ? null
                  : ModerationViolation.scamsAndFraud,
            )
            .execute();
        if (logSubject != null) {
          await db.moderationActionLogs
              .insertValue(
                caseId: 'case/1',
                logId: Ulid().toUuid(),
                createdAt: now,
                subject: logSubject,
                action: ModerationAction.apply.name,
              )
              .execute();
        }
      });
    }

    testWithProfile(
      'failure: case does not exists',
      fn: () async {
        await withRetryPubApiClient((client) async {
          await expectApiException(
            client.postReport(
              ReportForm(
                email: 'user2@pub.dev',
                subject: 'package-version:oxygen/1.2.0',
                caseId: 'case/1',
                message: 'Huston, we have a problem.',
              ),
            ),
            code: 'NotFound',
            status: 404,
            message: 'Could not find `case_id \"case/1\"`.',
          );
        });
      },
    );

    testWithProfile(
      'failure: case is not closed',
      fn: () async {
        await _prepareApplied(status: ModerationStatus.pending);
        await withRetryPubApiClient((client) async {
          await expectApiException(
            client.postReport(
              ReportForm(
                email: 'user2@pub.dev',
                subject: 'package-version:oxygen/1.2.0',
                caseId: 'case/1',
                message: 'Huston, we have a problem.',
              ),
            ),
            code: 'InvalidInput',
            status: 400,
            message: 'The reported case is not closed yet.',
          );
        });
      },
    );

    testWithProfile(
      'failure: subject is not on the case',
      fn: () async {
        await _prepareApplied();
        await withRetryPubApiClient((client) async {
          await expectApiException(
            client.postReport(
              ReportForm(
                email: 'user2@pub.dev',
                subject: 'package-version:oxygen/1.2.0',
                caseId: 'case/1',
                message: 'Huston, we have a problem.',
              ),
            ),
            code: 'InvalidInput',
            status: 400,
            message:
                'The reported case has no resolution on subject "package-version:oxygen/1.2.0".',
          );
        });
      },
    );

    testWithProfile(
      'unauthenticated appeal success, second appeal fails',
      fn: () async {
        await _prepareApplied(logSubject: 'package-version:oxygen/1.2.0');

        // first report: success
        await withRetryPubApiClient((client) async {
          final msg = await client.postReport(
            ReportForm(
              email: 'user2@pub.dev',
              subject: 'package-version:oxygen/1.2.0',
              caseId: 'case/1',
              message: 'Huston, we have a problem.',
            ),
          );

          expect(msg.message, 'The appeal was submitted successfully.');
          expect(fakeEmailSender.sentMessages, hasLength(1));
          final email = fakeEmailSender.sentMessages.single;
          expect(email.from.email, 'noreply@pub.dev');
          expect(email.recipients.single.email, 'support@pub.dev');
          expect(email.ccRecipients.single.email, 'user2@pub.dev');
          expect(email.bodyText, contains('[content-moderation-appeal]'));
          expect(
            email.bodyText,
            isNot(contains('[content-moderation-request]')),
          );

          final mc = (await adminBackend.fetchModerationCasesWithLogs())
              .map((e) => e.$1)
              .where((e) => e.caseId != 'case/1')
              .single;
          expect(mc.kind, 'appeal');
          expect(mc.subject, 'package-version:oxygen/1.2.0');
          expect(mc.reporterEmail, 'user2@pub.dev');
          expect(mc.appealedCaseId, 'case/1');
          expect(mc.isSubjectOwner, false);
        });

        // second report: rejected
        await withRetryPubApiClient((client) async {
          await expectApiException(
            client.postReport(
              ReportForm(
                email: 'user2@pub.dev',
                subject: 'package-version:oxygen/1.2.0',
                caseId: 'case/1',
                message: 'Huston, we have a problem.',
              ),
            ),
            code: 'InvalidInput',
            status: 400,
            message:
                'You have previously appealed this incident, we are unable to accept another appeal.',
          );
        });
      },
    );

    testWithProfile(
      'authenticated appeal success',
      fn: () async {
        await _prepareApplied(logSubject: 'package-version:oxygen/1.2.0');

        await withFakeAuthRetryPubApiClient(email: 'admin@pub.dev', (
          client,
        ) async {
          final msg = await client.postReport(
            ReportForm(
              subject: 'package-version:oxygen/1.2.0',
              caseId: 'case/1',
              message: 'Huston, we have a problem.',
            ),
          );

          expect(msg.message, 'The appeal was submitted successfully.');
          expect(fakeEmailSender.sentMessages, hasLength(1));
          final email = fakeEmailSender.sentMessages.single;
          expect(email.from.email, 'noreply@pub.dev');
          expect(email.recipients.single.email, 'support@pub.dev');
          expect(email.ccRecipients.single.email, 'admin@pub.dev');
          expect(email.bodyText, contains('[content-moderation-appeal]'));
          expect(
            email.bodyText,
            isNot(contains('[content-moderation-request]')),
          );

          final mc = (await adminBackend.fetchModerationCasesWithLogs())
              .map((e) => e.$1)
              .where((e) => e.caseId != 'case/1')
              .single;
          expect(mc.kind, 'appeal');
          expect(mc.subject, 'package-version:oxygen/1.2.0');
          expect(mc.reporterEmail, 'admin@pub.dev');
          expect(mc.appealedCaseId, 'case/1');
          expect(mc.isSubjectOwner, true);
        });
      },
    );
  });
}
