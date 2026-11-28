// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:_pub_shared/data/account_api.dart';
import 'package:_pub_shared/data/admin_api.dart';
import 'package:pub_dev/admin/backend.dart';
import 'package:pub_dev/admin/models.dart';
import 'package:pub_dev/database/database.dart';
import 'package:pub_dev/database/schema.dart';
import 'package:pub_dev/shared/datastore.dart';
import 'package:pub_dev/shared/exceptions.dart';
import 'package:test/test.dart';
import 'package:typed_sql/typed_sql.dart';

import '../database/moderation_sql_utils.dart';
import '../shared/test_models.dart';
import '../shared/test_services.dart';

void main() {
  group('moderation case Datastore mirror', () {
    testWithProfile(
      'report, moderate, resolve and delete are mirrored to Datastore',
      expectedLogMessages: [
        RegExp(
          r'SHOUT Deleting object from public bucket: ".*/api/archives/oxygen-.*.tar.gz".',
        ),
      ],
      fn: () async {
        await withRetryPubApiClient((client) async {
          await client.postReport(
            ReportForm(
              email: 'user@pub.dev',
              subject: 'package:oxygen',
              message: 'Huston, we have a problem.',
            ),
          );
        });
        await expectModerationCasesInDatastoreMatchSql();
        final mc = (await dbService.query<ModerationCase>().run().single);

        final api = createPubApiClient(authToken: siteAdminToken);
        for (final state in ['true', 'false', 'true']) {
          await api.adminInvokeAction(
            'moderate-package',
            AdminInvokeActionArguments(
              arguments: {
                'case': mc.caseId,
                'package': 'oxygen',
                'state': state,
                'note': 'state $state',
              },
            ),
          );
        }
        await expectModerationCasesInDatastoreMatchSql();
        final logs = await primaryDatabase.withRetry(
          (db) => db.moderationActionLogs.fetch(),
        );
        expect(logs.map((l) => l.action).toSet(), {'apply', 'revert'});
        expect(logs, hasLength(3));

        await api.adminInvokeAction(
          'moderation-case-resolve',
          AdminInvokeActionArguments(
            arguments: {
              'case': mc.caseId,
              'grounds': 'policy',
              'violation': 'scope_of_platform_service',
              'reason': 'This is a long enough reason.',
            },
          ),
        );
        await expectModerationCasesInDatastoreMatchSql();

        await api.adminInvokeAction(
          'moderation-case-delete',
          AdminInvokeActionArguments(arguments: {'case': mc.caseId}),
        );
        await expectModerationCasesInDatastoreMatchSql();
        expect(
          await primaryDatabase.withRetry(
            (db) => db.moderationActionLogs.fetch(),
          ),
          isEmpty,
        );
      },
    );

    testWithProfile(
      'action log append keeps the logId of the unchanged entries',
      expectedLogMessages: [
        RegExp(
          r'SHOUT Deleting object from public bucket: ".*/api/archives/oxygen-.*.tar.gz".',
        ),
      ],
      fn: () async {
        final api = createPubApiClient(authToken: siteAdminToken);
        final rs = await api.adminInvokeAction(
          'moderation-case-create',
          AdminInvokeActionArguments(arguments: {'subject': 'package:oxygen'}),
        );
        final caseId = rs.output['caseId'] as String;

        Future<List<String>> logIds() async {
          final logs = await adminBackend.fetchModerationActionLogs(caseId);
          return logs.map((l) => l.logId).toList();
        }

        Future<void> moderate(String state) async {
          await api.adminInvokeAction(
            'moderate-package',
            AdminInvokeActionArguments(
              arguments: {
                'case': caseId,
                'package': 'oxygen',
                'state': state,
                'note': 'state $state',
              },
            ),
          );
        }

        await moderate('true');
        final one = await logIds();
        expect(one, hasLength(1));

        await moderate('false');
        final two = await logIds();
        expect(two, hasLength(2));
        expect(two.first, one.single);
        expect(two[0].compareTo(two[1]), lessThan(0));

        // mirroring an up-to-date case is a no-op
        expect(
          await adminBackend.mirrorModerationCaseToDatastore(caseId),
          false,
        );
        expect(await logIds(), two);
        await expectModerationCasesInDatastoreMatchSql();
      },
    );

    testWithProfile(
      'failed Datastore mirror does not fail the SQL write, backfill repairs it',
      fn: () async {
        final api = createPubApiClient(authToken: siteAdminToken);
        final rs = await api.adminInvokeAction(
          'moderation-case-create',
          AdminInvokeActionArguments(arguments: {'subject': 'package:oxygen'}),
        );
        final caseId = rs.output['caseId'] as String;
        expect(await adminBackend.backfillModerationCasesDatastoreFromSql(), 0);

        // missing entity
        await withRetryTransaction(dbService, (tx) async {
          tx.delete(adminBackend.moderationCaseKey(caseId));
        });
        expect(await adminBackend.backfillModerationCasesDatastoreFromSql(), 1);
        await expectModerationCasesInDatastoreMatchSql();

        // stale entity
        await withRetryTransaction(dbService, (tx) async {
          final mc = await tx.lookupValue<ModerationCase>(
            adminBackend.moderationCaseKey(caseId),
          );
          mc.subject = 'package:other';
          mc.addActionLogEntry('package:other', ModerationAction.apply, null);
          tx.insert(mc);
        });
        expect(await adminBackend.backfillModerationCasesDatastoreFromSql(), 1);
        await expectModerationCasesInDatastoreMatchSql();

        // entity without a SQL row is kept
        await primaryDatabase.withRetry(
          (db) => db.moderationCases.delete(caseId).execute(),
        );
        expect(await adminBackend.backfillModerationCasesDatastoreFromSql(), 0);
        expect(await adminBackend.lookupModerationCase(caseId), isNotNull);
      },
    );

    testWithProfile(
      'failing action log append is not swallowed',
      fn: () async {
        await expectLater(
          adminBackend.appendModerationActionLog(
            'missing-case',
            'package:oxygen',
            ModerationAction.apply,
            'note',
          ),
          throwsA(isA<NotFoundException>()),
        );
        expect(
          await primaryDatabase.withRetry(
            (db) => db.moderationActionLogs.fetch(),
          ),
          isEmpty,
        );
      },
    );

    testWithProfile(
      'action log append is idempotent only for the same action and note',
      fn: () async {
        final mc = await adminBackend.createModerationCase(
          caseId: 'case-idempotent',
          reporterEmail: 'reporter@example.com',
          source: ModerationSource.trustedFlagger,
          kind: ModerationKind.notification,
          status: ModerationStatus.pending,
          subject: 'package:oxygen',
          isSubjectOwner: false,
          url: null,
          appealedCaseId: null,
        );
        Future<void> append(ModerationAction a, String? note) => adminBackend
            .appendModerationActionLog(mc.caseId, 'package:oxygen', a, note);
        Future<int> count() async =>
            (await adminBackend.fetchModerationActionLogs(mc.caseId)).length;

        await append(ModerationAction.apply, 'a');
        await append(ModerationAction.apply, 'a');
        expect(await count(), 1);

        await append(ModerationAction.apply, 'b');
        expect(await count(), 2);

        await append(ModerationAction.revert, 'b');
        expect(await count(), 3);
      },
    );

    testWithProfile(
      'resolve derives the status from the action logs of the appealed case',
      expectedLogMessages: [
        RegExp(
          r'SHOUT Deleting object from public bucket: ".*/api/archives/oxygen-.*.tar.gz".',
        ),
      ],
      fn: () async {
        final api = createPubApiClient(authToken: siteAdminToken);
        final rs = await api.adminInvokeAction(
          'moderation-case-create',
          AdminInvokeActionArguments(arguments: {'subject': 'package:oxygen'}),
        );
        final caseId = rs.output['caseId'] as String;
        await api.adminInvokeAction(
          'moderate-package',
          AdminInvokeActionArguments(
            arguments: {'case': caseId, 'package': 'oxygen', 'state': 'true'},
          ),
        );
        await api.adminInvokeAction(
          'moderation-case-resolve',
          AdminInvokeActionArguments(
            arguments: {
              'case': caseId,
              'grounds': 'policy',
              'violation': 'scope_of_platform_service',
              'reason': 'This is a long enough reason.',
            },
          ),
        );
        final row = await adminBackend.lookupModerationCaseRow(caseId);
        expect(row!.status, ModerationStatus.moderationApplied);
        expect(row.resolvedAt, isNotNull);

        // the case is closed
        await expectLater(
          api.adminInvokeAction(
            'moderation-case-resolve',
            AdminInvokeActionArguments(arguments: {'case': caseId}),
          ),
          throwsException,
        );
        await expectModerationCasesInDatastoreMatchSql();
      },
    );
  });
}
