// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:clock/clock.dart';
import 'package:pub_dev/database/database.dart';
import 'package:pub_dev/database/schema.dart';
import 'package:pub_dev/fake/backend/fake_email_sender.dart';
import 'package:pub_dev/service/email/backend.dart';
import 'package:pub_dev/service/email/email_templates.dart';
import 'package:pub_dev/service/email/models.dart';
import 'package:test/test.dart';
import 'package:typed_sql/typed_sql.dart';

import '../../shared/test_services.dart';

Future<String> _enqueue(EmailMessage msg) =>
    primaryDatabase.transactWithRetry((db) => emailBackend.enqueue(db, msg));

Future<String> _enqueueTestEmail() => _enqueue(
  createInviteEmail(
    invitedEmail: 'recipient@pub.dev',
    subject: 'subject',
    inviteText: 'invite text',
    consentUrl: 'https://pub.dev/consent',
  ),
);

void main() {
  group('EmailBackend', () {
    testWithProfile(
      'one immediate success + one success on second attempt',
      fn: () async {
        fakeEmailSender.failNextMessageCount = 1;
        final entry = await _enqueue(
          EmailMessage(
            EmailAddress('from@pub.dev'),
            [EmailAddress('to1@pub.dev'), EmailAddress('to2@pub.dev')],
            'subj',
            'body',
          ),
        );
        await emailBackend.trySendOutgoingEmail(entry);
        expect(fakeEmailSender.sentMessages, hasLength(1));
        final email = fakeEmailSender.sentMessages.single;
        expect(email.from.email, 'from@pub.dev');
        expect(email.subject, 'subj');
        expect(email.bodyText, 'body');

        await withClock(
          Clock.fixed(clock.now().add(Duration(hours: 8))),
          () async {
            expect(await emailBackend.trySendAllOutgoingEmails(), 1);
            expect(fakeEmailSender.sentMessages, hasLength(2));
          },
        );
        expect(await emailBackend.trySendAllOutgoingEmails(), 0);
        expect(fakeEmailSender.sentMessages, hasLength(2));
        expect(
          fakeEmailSender.sentMessages
              .expand((e) => e.recipients.map((a) => a.email))
              .toSet(),
          {'to1@pub.dev', 'to2@pub.dev'},
        );
      },
    );

    testWithProfile(
      'only failed attempts',
      fn: () async {
        fakeEmailSender.failNextMessageCount = outgoingEmailMaxAttempts;
        await _enqueue(
          EmailMessage(
            EmailAddress('from@pub.dev'),
            [EmailAddress('to@pub.dev')],
            'subj',
            'body',
          ),
        );

        for (var i = 0; i < outgoingEmailMaxAttempts; i++) {
          await withClock(
            Clock.fixed(clock.now().add(Duration(hours: i * 8))),
            () async {
              expect(await emailBackend.deleteDeadOutgoingEmails(), 0);
              expect(await emailBackend.trySendAllOutgoingEmails(), 0);
              expect(fakeEmailSender.sentMessages, isEmpty);
            },
          );
        }

        await withClock(
          Clock.fixed(clock.now().add(Duration(days: 7))),
          () async {
            expect(await emailBackend.trySendAllOutgoingEmails(), 0);
            expect(fakeEmailSender.sentMessages, isEmpty);
            expect(await emailBackend.deleteDeadOutgoingEmails(), 1);
          },
        );
      },
    );

    testWithProfile(
      'pending claim prevents sending',
      fn: () async {
        final entry = await _enqueue(
          EmailMessage(
            EmailAddress('from@pub.dev'),
            [EmailAddress('to1@pub.dev'), EmailAddress('to2@pub.dev')],
            'subj',
            'body',
          ),
        );

        fakeEmailSender.failNextMessageCount = 1;
        await withClock(
          Clock.fixed(clock.now().add(Duration(hours: 1))),
          () async {
            expect(await emailBackend.trySendAllOutgoingEmails(), 1);
            expect(await emailBackend.deleteDeadOutgoingEmails(), 0);
            final pending = await primaryDatabase.withRetry(
              (db) => db.outgoingEmails.byKey(entry).fetch(),
            );
            expect(pending, isNotNull);
            expect(pending!.recipientEmailsJson.value as List, hasLength(1));
          },
        );

        // emails on a claimed entry won't be sent out
        await withClock(
          Clock.fixed(clock.now().add(Duration(hours: 3))),
          () async {
            await primaryDatabase.withRetry(
              (db) => db.outgoingEmails
                  .byKey(entry)
                  .update((_, set) => set(claimId: 'claim-uuid'.asExpr))
                  .execute(),
            );
            expect(await emailBackend.trySendAllOutgoingEmails(), 0);
            expect(await emailBackend.deleteDeadOutgoingEmails(), 0);
          },
        );

        // eventually it gets deleted
        await withClock(
          Clock.fixed(clock.now().add(Duration(hours: 12))),
          () async {
            expect(await emailBackend.trySendAllOutgoingEmails(), 0);
            expect(await emailBackend.deleteDeadOutgoingEmails(), 1);
          },
        );
      },
    );
  });

  group('SQL migration', () {
    testWithProfile(
      'trySendOutgoingEmail deletes the SQL row on success',
      fn: () async {
        final email = await _enqueueTestEmail();

        final sent = await emailBackend.trySendOutgoingEmail(email);
        expect(sent, 1);

        final row = await primaryDatabase.withRetry(
          (db) => db.outgoingEmails.byKey(email).fetch(),
        );
        expect(row, isNull);
      },
    );

    testWithProfile(
      'trySendOutgoingEmail updates the SQL row after a failed attempt',
      fn: () async {
        fakeEmailSender.failNextMessageCount = 1;
        final email = await _enqueueTestEmail();

        final sent = await emailBackend.trySendOutgoingEmail(email);
        expect(sent, 0);

        final row = await primaryDatabase.withRetry(
          (db) => db.outgoingEmails.byKey(email).fetch(),
        );
        expect(row, isNotNull);
        expect(row!.attempts, 1);
        expect(row.claimId, isNull);
        expect(row.fromEmail, 'invites@pub.dev');
      },
    );

    testWithProfile(
      'deleteDeadOutgoingEmails removes dead rows in bulk',
      fn: () async {
        final email = await _enqueueTestEmail();
        await primaryDatabase.withRetry(
          (db) => db.outgoingEmails
              .byKey(email)
              .update(
                (_, set) => set(attempts: outgoingEmailMaxAttempts.asExpr),
              )
              .execute(),
        );

        expect(
          await primaryDatabase.withRetry(
            (db) => db.outgoingEmails.byKey(email).fetch(),
          ),
          isNotNull,
        );

        await emailBackend.deleteDeadOutgoingEmails();

        expect(
          await primaryDatabase.withRetry(
            (db) => db.outgoingEmails.byKey(email).fetch(),
          ),
          isNull,
        );
      },
    );

    testWithProfile(
      'deleteDeadOutgoingEmails removes rows with an expired claim',
      fn: () async {
        final email = await _enqueueTestEmail();
        await primaryDatabase.withRetry(
          (db) => db.outgoingEmails
              .byKey(email)
              .update(
                (_, set) => set(
                  claimId: 'claim'.asExpr,
                  lastAttemptedAt: clock
                      .now()
                      .toUtc()
                      .subtract(
                        outgoingEmailClaimExpiration + Duration(minutes: 1),
                      )
                      .asExpr,
                ),
              )
              .execute(),
        );

        await emailBackend.deleteDeadOutgoingEmails();

        expect(
          await primaryDatabase.withRetry(
            (db) => db.outgoingEmails.byKey(email).fetch(),
          ),
          isNull,
        );
      },
    );
  });
}
