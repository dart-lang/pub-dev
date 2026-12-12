// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:_pub_shared/data/admin_api.dart';
import 'package:pub_dev/admin/backend.dart';
import 'package:pub_dev/admin/models.dart';
import 'package:pub_dev/database/database.dart';
import 'package:pub_dev/database/schema.dart';
import 'package:pub_dev/shared/exceptions.dart';
import 'package:test/test.dart';
import 'package:typed_sql/typed_sql.dart';

import '../shared/test_models.dart';
import '../shared/test_services.dart';

void main() {
  group('moderation case SQL', () {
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

        expect(await logIds(), two);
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
      'resolve derives the status from the action logs of the case',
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
      },
    );
  });
}
