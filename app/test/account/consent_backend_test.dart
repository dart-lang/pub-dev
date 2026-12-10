// Copyright (c) 2020, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:_pub_shared/data/account_api.dart' as account_api;
import 'package:_pub_shared/data/package_api.dart';
import 'package:_pub_shared/data/publisher_api.dart';
import 'package:gcloud/db.dart';
import 'package:pub_dev/account/agent.dart';
import 'package:pub_dev/account/backend.dart';
import 'package:pub_dev/account/consent_backend.dart';
import 'package:pub_dev/account/models.dart';
import 'package:pub_dev/audit/backend.dart';
import 'package:pub_dev/audit/models.dart';
import 'package:pub_dev/database/database.dart';
import 'package:pub_dev/database/schema.dart';
import 'package:pub_dev/fake/backend/fake_auth_provider.dart';
import 'package:pub_dev/fake/backend/fake_email_sender.dart';
import 'package:pub_dev/package/backend.dart';
import 'package:pub_dev/service/email/models.dart';
import 'package:pub_dev/shared/configuration.dart';
import 'package:test/test.dart';
import 'package:typed_sql/typed_sql.dart';

import '../database/publisher_sql_utils.dart';
import '../shared/handlers_test_utils.dart';
import '../shared/test_models.dart';
import '../shared/test_services.dart';

void main() {
  group('Uploader invite', () {
    Future<void> sendUploadInvite({String adminEmail = 'admin@pub.dev'}) async {
      await withFakeAuthRetryPubApiClient(
        email: adminEmail,
        pubHostedUrl: activeConfiguration.primarySiteUri.toString(),
        (client) async {
          await client.invitePackageUploader(
            'oxygen',
            InviteUploaderRequest(email: userAtPubDevEmail),
          );
        },
      );
    }

    Future<String?> inviteUploader({
      String adminEmail = 'admin@pub.dev',
    }) async {
      await sendUploadInvite(adminEmail: adminEmail);

      String? consentId;
      await withFakeAuthRequestContext(userAtPubDevEmail, () async {
        final authenticatedUser = await requireAuthenticatedWebUser();
        final user = authenticatedUser.user;
        final consentRow = (await _queryConsents()).single;
        final consent = await consentBackend.getConsent(
          consentRow.id,
          user.email!,
        );
        expect(consent.descriptionHtml, contains('/packages/oxygen'));
        expect(consent.descriptionHtml, contains('publish new versions'));
        consentId = consentRow.id;
      });

      final page = await auditBackend.listRecordsForPackage('oxygen');
      expect(
        page.records.map((e) => e.summary),
        contains(
          '`$adminEmail` invited `user@pub.dev` to be an uploader for package `oxygen`.',
        ),
      );

      // The Datastore entity is kept as a copy of the SQL row.
      final copies = await dbService.query<Consent>().run().toList();
      expect(copies.map((c) => c.consentId), [
        (await _queryConsents()).single.id,
      ]);
      expect(await dbService.query<AuditLogRecord>().run().toList(), isEmpty);
      final auditRows = await primaryDatabase.withRetry(
        (db) => db.auditLogRecords.fetch(),
      );
      expect(
        auditRows.map((r) => r.summary),
        contains(
          '`$adminEmail` invited `user@pub.dev` to be an uploader for package `oxygen`.',
        ),
      );

      return consentId;
    }

    testWithProfile(
      'Non-admin cannot invite',
      fn: () async {
        final rs = inviteUploader(adminEmail: 'other@pub.dev');
        await expectApiException(
          rs,
          status: 403,
          code: 'InsufficientPermissions',
        );
      },
    );

    testWithProfile(
      'Uploader invite accepted',
      fn: () async {
        final consentId = await inviteUploader();
        final client = await createFakeAuthPubApiClient(
          email: userAtPubDevEmail,
        );
        final rs = await client.resolveConsent(
          consentId!,
          account_api.ConsentResult(granted: true),
        );
        expect(rs.granted, true);

        final page = await auditBackend.listRecordsForPackage('oxygen');
        expect(
          page.records.map((e) => e.summary),
          contains(
            '`user@pub.dev` accepted uploader invite for package `oxygen`.',
          ),
        );
      },
    );

    testWithProfile(
      'Uploader invite rejected',
      fn: () async {
        final consentId = await inviteUploader();
        final client = await createFakeAuthPubApiClient(
          email: userAtPubDevEmail,
        );
        final rs = await client.resolveConsent(
          consentId!,
          account_api.ConsentResult(granted: false),
        );
        expect(rs.granted, false);

        final page = await auditBackend.listRecordsForPackage('oxygen');
        expect(
          page.records.map((e) => e.summary),
          contains(
            '`user@pub.dev` rejected uploader invite for package `oxygen`.',
          ),
        );
      },
    );

    testWithProfile(
      'Uploader invite rejected concurrently writes a single audit record',
      fn: () async {
        final consentId = await inviteUploader();
        final client = await createFakeAuthPubApiClient(
          email: userAtPubDevEmail,
        );
        await Future.wait([
          for (var i = 0; i < 2; i++)
            client
                .resolveConsent(
                  consentId!,
                  account_api.ConsentResult(granted: false),
                )
                .then<void>((_) {}, onError: (_) {}),
        ]);

        final page = await auditBackend.listRecordsForPackage('oxygen');
        expect(
          page.records.where(
            (e) =>
                e.summary ==
                '`user@pub.dev` rejected uploader invite for package `oxygen`.',
          ),
          hasLength(1),
        );
      },
    );

    testWithProfile(
      'Uploader invite accessed with a different account',
      fn: () async {
        final consentId = await inviteUploader();
        final client = await createFakeAuthPubApiClient(email: 'other@pub.dev');
        await expectApiException(
          client.consentInfo(consentId!),
          status: 400,
          code: 'InvalidInput',
          message:
              'This invitation is not for the user account currently logged in (`other@pub.dev`).',
        );
        await expectApiException(
          client.resolveConsent(
            consentId,
            account_api.ConsentResult(granted: true),
          ),
          status: 400,
          code: 'InvalidInput',
          message: 'email aliases are not supported',
        );

        // The invite is still available for the intended account.
        final userClient = await createFakeAuthPubApiClient(
          email: userAtPubDevEmail,
        );
        final rs = await userClient.resolveConsent(
          consentId,
          account_api.ConsentResult(granted: true),
        );
        expect(rs.granted, true);
      },
    );

    testWithProfile(
      'Uploader invite expired',
      fn: () async {
        final consentId = await inviteUploader();
        await _expireConsent(consentId);

        final page = await auditBackend.listRecordsForPackage('oxygen');
        expect(
          page.records.map((e) => e.summary),
          contains(
            'Uploader invite for package `oxygen` expired, `user@pub.dev` did not respond.',
          ),
        );
      },
    );

    testWithProfile(
      'Duplicate uploader invite',
      fn: () async {
        expect(fakeEmailSender.sentMessages, hasLength(0));

        await sendUploadInvite();
        expect(fakeEmailSender.sentMessages, hasLength(1));
        expect(await _queryConsents(), hasLength(1));

        await sendUploadInvite();
        expect(fakeEmailSender.sentMessages, hasLength(1));
        expect(await _queryConsents(), hasLength(1));
      },
    );

    testWithProfile(
      'Uploader invite denied - original user is no longer admin',
      fn: () async {
        final consentId = await inviteUploader();

        // remove original admin
        await withFakeAuthRequestContext('other@pub.dev', () async {
          final agent = await requireAuthenticatedWebUser();
          await packageBackend.updatePackageDraft('oxygen', (p) {
            p.uploaders = [agent.userId];
            return true;
          });
        });

        final client = await createFakeAuthPubApiClient(
          email: userAtPubDevEmail,
        );
        final rs = client.resolveConsent(
          consentId!,
          account_api.ConsentResult(granted: true),
        );
        await expectApiException(
          rs,
          status: 403,
          code: 'InsufficientPermissions',
        );
      },
    );
  });

  group('Publisher contact', () {
    Future<void> sendContactInvite({
      String adminEmail = 'admin@pub.dev',
    }) async {
      final adminClient = await createFakeAuthPubApiClient(email: adminEmail);
      await adminClient.updatePublisher(
        'example.com',
        UpdatePublisherRequest(contactEmail: 'info@example.com'),
      );
    }

    Future<String?> inviteContact({String adminEmail = 'admin@pub.dev'}) async {
      await sendContactInvite(adminEmail: adminEmail);

      String? consentId;
      await withFakeAuthRequestContext(userAtPubDevEmail, () async {
        final authenticatedUser = await requireAuthenticatedWebUser();
        final user = authenticatedUser.user;
        final consentRow = (await _queryConsents()).single;
        final consent = await consentBackend.getConsent(
          consentRow.id,
          user.email!,
        );
        expect(consent.descriptionHtml, contains('/publishers/example.com'));
        expect(consent.descriptionHtml, contains('contact email means'));
        consentId = consentRow.id;
      });

      final page = await auditBackend.listRecordsForPublisher('example.com');
      expect(
        page.records.map((e) => e.summary),
        contains(
          '`$adminEmail` invited `info@example.com` to be contact email for publisher `example.com`.',
        ),
      );
      return consentId;
    }

    testWithProfile(
      'Non-admin cannot invite',
      fn: () async {
        final rs = inviteContact(adminEmail: 'other@pub.dev');
        await expectApiException(
          rs,
          status: 403,
          code: 'InsufficientPermissions',
        );
      },
    );

    testWithProfile(
      'Publisher contact accepted',
      fn: () async {
        final consentId = await inviteContact();

        final client = await createFakeAuthPubApiClient(
          email: userAtPubDevEmail,
        );
        final rs = await client.resolveConsent(
          consentId!,
          account_api.ConsentResult(granted: true),
        );
        expect(rs.granted, true);

        final page = await auditBackend.listRecordsForPublisher('example.com');
        expect(
          page.records.map((e) => e.summary),
          contains(
            '`user@pub.dev` accepted `info@example.com` to be contact email for publisher `example.com`.',
          ),
        );
      },
    );

    testWithProfile(
      'Publisher contact rejected',
      fn: () async {
        final consentId = await inviteContact();

        final client = await createFakeAuthPubApiClient(
          email: userAtPubDevEmail,
        );
        final rs = await client.resolveConsent(
          consentId!,
          account_api.ConsentResult(granted: false),
        );
        expect(rs.granted, false);

        final page = await auditBackend.listRecordsForPublisher('example.com');
        expect(
          page.records.map((e) => e.summary),
          contains(
            '`user@pub.dev` rejected contact invite of `info@example.com` for publisher `example.com`.',
          ),
        );
      },
    );

    testWithProfile(
      'Publisher contact expired',
      fn: () async {
        final consentId = await inviteContact();
        await _expireConsent(consentId);

        final page = await auditBackend.listRecordsForPublisher('example.com');
        expect(
          page.records.map((e) => e.summary),
          contains(
            'Contact invite for publisher `example.com` expired, `info@example.com` did not respond.',
          ),
        );
      },
    );

    testWithProfile(
      'Duplicate contact invite',
      fn: () async {
        expect(fakeEmailSender.sentMessages, hasLength(0));

        await sendContactInvite();
        expect(fakeEmailSender.sentMessages, hasLength(1));
        expect(await _queryConsents(), hasLength(1));

        await sendContactInvite();
        expect(fakeEmailSender.sentMessages, hasLength(1));
        expect(await _queryConsents(), hasLength(1));
      },
    );

    testWithProfile(
      'Publisher contact denied - original user is no longer admin',
      fn: () async {
        final consentId = await inviteContact();
        await _removeAdminRole('example.com', 'admin@pub.dev');

        final client = await createFakeAuthPubApiClient(
          email: userAtPubDevEmail,
        );
        final rs = client.resolveConsent(
          consentId!,
          account_api.ConsentResult(granted: true),
        );
        await expectApiException(
          rs,
          status: 403,
          code: 'InsufficientPermissions',
        );
      },
    );
  });

  group('Publisher member', () {
    Future<void> sendMemberInvite({String adminEmail = 'admin@pub.dev'}) async {
      final adminClient = await createFakeAuthPubApiClient(email: adminEmail);
      await adminClient.invitePublisherMember(
        'example.com',
        InviteMemberRequest(email: 'user@pub.dev'),
      );
    }

    Future<String?> inviteMember({String adminEmail = 'admin@pub.dev'}) async {
      await sendMemberInvite(adminEmail: adminEmail);

      String? consentId;
      await withFakeAuthRequestContext(userAtPubDevEmail, () async {
        final authenticatedUser = await requireAuthenticatedWebUser();
        final user = authenticatedUser.user;
        final consentRow = (await _queryConsents()).single;
        final consent = await consentBackend.getConsent(
          consentRow.id,
          user.email!,
        );
        expect(consent.descriptionHtml, contains('/publishers/example.com'));
        expect(
          consent.descriptionHtml,
          contains('perform administrative actions'),
        );
        consentId = consentRow.id;
      });

      final page = await auditBackend.listRecordsForPublisher('example.com');
      expect(
        page.records.map((e) => e.summary),
        contains(
          '`$adminEmail` invited `user@pub.dev` to be a member for publisher `example.com`.',
        ),
      );

      return consentId;
    }

    testWithProfile(
      'Non-admin cannot invite',
      fn: () async {
        final rs = inviteMember(adminEmail: 'other@pub.dev');
        await expectApiException(
          rs,
          status: 403,
          code: 'InsufficientPermissions',
        );
      },
    );

    testWithProfile(
      'Publisher member accepted',
      fn: () async {
        final consentId = await inviteMember();

        final client = await createFakeAuthPubApiClient(
          email: userAtPubDevEmail,
        );
        final rs = await client.resolveConsent(
          consentId!,
          account_api.ConsentResult(granted: true),
        );
        expect(rs.granted, true);

        final page = await auditBackend.listRecordsForPublisher('example.com');
        expect(
          page.records.map((e) => e.summary),
          contains(
            '`user@pub.dev` accepted member invite for publisher `example.com`.',
          ),
        );
      },
    );

    testWithProfile(
      'Publisher member rejected',
      fn: () async {
        final consentId = await inviteMember();

        final client = await createFakeAuthPubApiClient(
          email: userAtPubDevEmail,
        );
        final rs = await client.resolveConsent(
          consentId!,
          account_api.ConsentResult(granted: false),
        );
        expect(rs.granted, false);

        final page = await auditBackend.listRecordsForPublisher('example.com');
        expect(
          page.records.map((e) => e.summary),
          contains(
            '`user@pub.dev` rejected member invite for publisher `example.com`.',
          ),
        );
      },
    );

    testWithProfile(
      'Publisher member invite accessed with a different account',
      fn: () async {
        final consentId = await inviteMember();
        final client = await createFakeAuthPubApiClient(email: 'other@pub.dev');
        await expectApiException(
          client.consentInfo(consentId!),
          status: 400,
          code: 'InvalidInput',
          message:
              'This invitation is not for the user account currently logged in (`other@pub.dev`).',
        );
        await expectApiException(
          client.resolveConsent(
            consentId,
            account_api.ConsentResult(granted: true),
          ),
          status: 400,
          code: 'InvalidInput',
          message: 'email aliases are not supported',
        );

        // The invite is still available for the intended account.
        final userClient = await createFakeAuthPubApiClient(
          email: userAtPubDevEmail,
        );
        final rs = await userClient.resolveConsent(
          consentId,
          account_api.ConsentResult(granted: true),
        );
        expect(rs.granted, true);
      },
    );

    testWithProfile(
      'Publisher member expired',
      fn: () async {
        final consentId = await inviteMember();
        await _expireConsent(consentId);

        final page = await auditBackend.listRecordsForPublisher('example.com');
        expect(
          page.records.map((e) => e.summary),
          contains(
            'Member invite for publisher `example.com` expired, `user@pub.dev` did not respond.',
          ),
        );
      },
    );

    testWithProfile(
      'Duplicate member invite',
      fn: () async {
        expect(fakeEmailSender.sentMessages, hasLength(0));

        await sendMemberInvite();
        expect(fakeEmailSender.sentMessages, hasLength(1));
        expect(await _queryConsents(), hasLength(1));

        await sendMemberInvite();
        expect(fakeEmailSender.sentMessages, hasLength(1));
        expect(await _queryConsents(), hasLength(1));
      },
    );

    testWithProfile(
      'Publisher member denied - original user is no longer admin',
      fn: () async {
        final consentId = await inviteMember();
        await _removeAdminRole('example.com', 'admin@pub.dev');

        final client = await createFakeAuthPubApiClient(
          email: userAtPubDevEmail,
        );
        final rs = client.resolveConsent(
          consentId!,
          account_api.ConsentResult(granted: true),
        );
        await expectApiException(
          rs,
          status: 403,
          code: 'InsufficientPermissions',
        );
      },
    );
  });

  group('Sanity check', () {
    testWithProfile(
      'consent parameter length',
      fn: () async {
        await withFakeAuthRetryPubApiClient(email: adminAtPubDevEmail, (
          c,
        ) async {
          await expectApiException(
            c.consentInfo('abcd' * 500),
            status: 400,
            code: 'InvalidInput',
          );
        });
      },
    );
  });

  group('SQL migration', () {
    testWithProfile(
      'migrateFromDatastore copies old entities only and keeps them',
      fn: () async {
        final old = _testConsent();
        old.created = old.created!.subtract(Duration(minutes: 5));
        final fresh = Consent.init(
          fromAgent: KnownAgents.pubSupport,
          email: 'fresh@pub.dev',
          kind: ConsentKind.packageUploader,
          args: ['oxygen'],
        );
        await dbService.commit(inserts: [old, fresh]);

        expect(await consentBackend.migrateFromDatastore(), 1);

        final row = await _fetchRow(old.consentId);
        expect(row, isNotNull);
        expect(row!.email, old.email);
        expect(row.dedupId, old.dedupId);
        expect(row.kind, ConsentKind.packageUploader);
        expect(row.argsJson.value, ['oxygen']);
        expect(row.fromAgent, KnownAgents.pubSupport);
        expect(row.notificationCount, 0);
        expect(row.lastNotifiedAt, isNull);
        expect(await _lookupInDatastore(old.consentId), isNotNull);
        expect(await _fetchRow(fresh.consentId), isNull);
        expect(await _lookupInDatastore(fresh.consentId), isNotNull);
      },
    );

    testWithProfile(
      'migrateFromDatastore is idempotent',
      fn: () async {
        final consent = _testConsent();
        await dbService.commit(inserts: [consent]);
        await consentBackend.migrateFromDatastore(minAge: Duration.zero);
        await consentBackend.migrateFromDatastore(minAge: Duration.zero);

        expect(await _queryConsents(), hasLength(1));
      },
    );

    testWithProfile(
      'migrateFromDatastore does not overwrite an existing row',
      fn: () async {
        final consent = _testConsent();
        await dbService.commit(inserts: [consent]);
        await consentBackend.migrateFromDatastore(minAge: Duration.zero);

        consent.fromAgent = 'stale';
        await dbService.commit(inserts: [consent]);
        await primaryDatabase.withRetry(
          (db) => db.consents
              .byKey(consent.consentId)
              .update((_, set) => set(notificationCount: 3.asExpr))
              .execute(),
        );

        await consentBackend.migrateFromDatastore(minAge: Duration.zero);

        final row = await _fetchRow(consent.consentId);
        expect(row!.fromAgent, KnownAgents.pubSupport);
        expect(row.notificationCount, 3);
      },
    );

    testWithProfile(
      'consent only in Datastore is copied on lookup',
      fn: () async {
        final consent = _testConsent();
        await dbService.commit(inserts: [consent]);
        expect(await _fetchRow(consent.consentId), isNull);

        await withFakeAuthRequestContext('uploader@pub.dev', () async {
          final user = (await requireAuthenticatedWebUser()).user;
          final rs = await consentBackend.getConsent(
            consent.consentId,
            user.email!,
          );
          expect(rs.titleText, contains('oxygen'));
        });

        expect(await _fetchRow(consent.consentId), isNotNull);
        expect(await _lookupInDatastore(consent.consentId), isNotNull);
      },
    );

    testWithProfile(
      'resolving the consent removes the row and the Datastore copy',
      fn: () async {
        final consent = _testConsent();
        await dbService.commit(inserts: [consent]);
        await consentBackend.migrateFromDatastore(minAge: Duration.zero);
        expect(await _fetchRow(consent.consentId), isNotNull);
        expect(await _lookupInDatastore(consent.consentId), isNotNull);

        await _expireConsent(consent.consentId);
        await consentBackend.deleteObsoleteConsents();

        expect(await _fetchRow(consent.consentId), isNull);
        expect(await _lookupInDatastore(consent.consentId), isNull);
      },
    );

    testWithProfile(
      'expired consent is not resurrected by migration',
      fn: () async {
        final consent = _testConsent();
        await dbService.commit(inserts: [consent]);
        await consentBackend.migrateFromDatastore(minAge: Duration.zero);

        await _expireConsent(consent.consentId);
        await consentBackend.deleteObsoleteConsents();
        expect(await _lookupInDatastore(consent.consentId), isNull);

        await consentBackend.migrateFromDatastore(minAge: Duration.zero);
        expect(await _fetchRow(consent.consentId), isNull);
      },
    );

    testWithProfile(
      'sending the notification updates the row and the copy',
      fn: () async {
        final consent = _testConsent();
        await dbService.commit(inserts: [consent]);
        await consentBackend.migrateFromDatastore(minAge: Duration.zero);

        await withFakeAuthRetryPubApiClient(
          email: 'admin@pub.dev',
          pubHostedUrl: activeConfiguration.primarySiteUri.toString(),
          (client) async {
            await client.invitePackageUploader(
              'oxygen',
              InviteUploaderRequest(email: userAtPubDevEmail),
            );
          },
        );
        final rows = await _queryConsents();
        final row = rows.singleWhere((r) => r.email == userAtPubDevEmail);
        expect(row.notificationCount, 1);
        expect(row.lastNotifiedAt, isNotNull);

        final copy = await _lookupInDatastore(row.id);
        expect(copy, isNotNull);
        expect(copy!.notificationCount, 1);
        expect(copy.lastNotified, row.lastNotifiedAt);
        expect(copy.dedupId, row.dedupId);
        expect(copy.email, row.email);
      },
    );

    testWithProfile(
      'updateFromAgent updates the Datastore copy',
      fn: () async {
        final consent = _testConsent();
        await dbService.commit(inserts: [consent]);
        await consentBackend.migrateFromDatastore(minAge: Duration.zero);

        await consentBackend.updateFromAgent(
          KnownAgents.pubSupport,
          'new-agent',
        );

        expect((await _fetchRow(consent.consentId))!.fromAgent, 'new-agent');
        expect(
          (await _lookupInDatastore(consent.consentId))!.fromAgent,
          'new-agent',
        );
      },
    );

    testWithProfile(
      'the notification OutgoingEmail is migrated to SQL',
      fn: () async {
        // Force the immediate send attempt to fail, so the `OutgoingEmail`
        // row survives (rather than being deleted right away), and we can
        // confirm it was migrated into SQL.
        fakeEmailSender.failNextMessageCount = 1;
        await withFakeAuthRetryPubApiClient(
          email: 'admin@pub.dev',
          pubHostedUrl: activeConfiguration.primarySiteUri.toString(),
          (client) async {
            await client.invitePackageUploader(
              'oxygen',
              InviteUploaderRequest(email: userAtPubDevEmail),
            );
          },
        );

        final rows = await primaryDatabase.withRetry(
          (db) => db.outgoingEmails.fetch(),
        );
        final row = rows.singleWhere(
          (r) =>
              (r.recipientEmailsJson.value as List).contains(userAtPubDevEmail),
        );
        expect(row.recipientEmailsJson.value, [userAtPubDevEmail]);

        final inDatastore = await dbService.lookupOrNull<OutgoingEmail>(
          dbService.emptyKey.append(OutgoingEmail, id: row.id),
        );
        expect(inDatastore, isNull);
      },
    );
  });
}

Consent _testConsent() => Consent.init(
  fromAgent: KnownAgents.pubSupport,
  email: 'uploader@pub.dev',
  kind: ConsentKind.packageUploader,
  args: ['oxygen'],
);

Future<List<ConsentRow>> _queryConsents() =>
    primaryDatabase.withRetry((db) => db.consents.fetch());

Future<ConsentRow?> _fetchRow(String consentId) =>
    primaryDatabase.withRetry((db) => db.consents.byKey(consentId).fetch());

Future<Consent?> _lookupInDatastore(String consentId) => dbService
    .lookupOrNull<Consent>(dbService.emptyKey.append(Consent, id: consentId));

Future<void> _expireConsent(String? consentId) async {
  await primaryDatabase.withRetry(
    (db) => db.consents
        .byKey(consentId!)
        .update((c, set) => set(expiresAt: c.createdAt))
        .execute(),
  );
  await consentBackend.deleteObsoleteConsents();
}

Future<void> _removeAdminRole(String publisherId, String email) async {
  await withFakeAuthRequestContext(email, () async {
    final agent = await requireAuthenticatedWebUser();
    await setPublisherMemberRole(publisherId, agent.userId, 'non-admin');
  });
}
