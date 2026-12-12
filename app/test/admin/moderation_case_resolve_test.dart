// Copyright (c) 2024, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:_pub_shared/data/account_api.dart';
import 'package:_pub_shared/data/admin_api.dart';
import 'package:clock/clock.dart';
import 'package:pub_dev/admin/backend.dart';
import 'package:pub_dev/admin/models.dart';
import 'package:pub_dev/database/schema.dart';
import 'package:test/test.dart';

import '../shared/test_models.dart';
import '../shared/test_services.dart';

void main() {
  group('resolve moderation case', () {
    Future<ModerationCaseRow> _prepare({
      String? appealCaseId,
      required bool? apply,
    }) async {
      await withRetryPubApiClient((client) async {
        await client.postReport(
          ReportForm(
            email: 'user@pub.dev',
            caseId: appealCaseId,
            subject: 'package:oxygen',
            message: 'Huston, we have a problem.',
          ),
        );
      });
      final list = (await adminBackend.fetchModerationCasesWithLogs()).map(
        (e) => e.$1,
      );
      final mc = list.reduce((a, b) => a.openedAt.isAfter(b.openedAt) ? a : b);

      if (apply != null) {
        final api = createPubApiClient(authToken: siteAdminToken);
        await api.adminInvokeAction(
          'moderate-package',
          AdminInvokeActionArguments(
            arguments: {
              'case': mc.caseId,
              'package': 'oxygen',
              'state': apply.toString(),
            },
          ),
        );
      }

      return (await adminBackend.lookupModerationCaseRow(mc.caseId))!;
    }

    Future<String> _close(
      String caseId, {
      String? grounds,
      String? violation,
      String? reason,
    }) async {
      // infer grounds and violation for test purposes
      if (reason != null) {
        grounds ??= ModerationGrounds.policy;
        violation ??= 'scope_of_platform_service';
      }
      final api = createPubApiClient(authToken: siteAdminToken);
      await api.adminInvokeAction(
        'moderation-case-resolve',
        AdminInvokeActionArguments(
          arguments: {
            'case': caseId,
            if (grounds != null) 'grounds': grounds,
            if (violation != null) 'violation': violation,
            if (reason != null) 'reason': reason,
          },
        ),
      );
      final mc = await adminBackend.lookupModerationCaseRow(caseId);
      return mc!.status;
    }

    Future<void> _verifyCaseExistence(String caseId, bool exists) async {
      final mc = await adminBackend.lookupModerationCaseRow(caseId);
      if (exists) {
        expect(mc, isNotNull);
      } else {
        expect(mc, isNull);
      }
    }

    testWithProfile(
      'notification: no action',
      fn: () async {
        final mc = await _prepare(apply: null);
        expect(await _close(mc.caseId), 'no-action');
        final closed = await adminBackend.lookupModerationCaseRow(mc.caseId);
        expect(closed!.grounds, ModerationGrounds.none);
      },
    );

    testWithProfile(
      'notification: apply moderation',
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
        final mc = await _prepare(apply: true);

        // cleanup doesn't remove case prematurely
        await _verifyCaseExistence(mc.caseId, true);
        await adminBackend.deleteModerationCases();
        await _verifyCaseExistence(mc.caseId, true);

        // close case
        expect(
          await _close(mc.caseId, reason: 'The package violated our policy.'),
          'moderation-applied',
        );
        final closed = await adminBackend.lookupModerationCaseRow(mc.caseId);
        expect(closed!.grounds, ModerationGrounds.policy);
        expect(closed.violation, 'scope_of_platform_service');

        // cleanup does remove case after the threshold is reached
        await _verifyCaseExistence(mc.caseId, true);
        await withClock(
          Clock.fixed(clock.fromNow(days: 365 * 3)),
          () => adminBackend.deleteModerationCases(),
        );
        await _verifyCaseExistence(mc.caseId, false);
      },
    );

    testWithProfile(
      'appeal no action: revert',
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
        final mc1 = await _prepare(apply: null);
        await _close(mc1.caseId);

        final mc = await _prepare(apply: true, appealCaseId: mc1.caseId);
        expect(
          await _close(mc.caseId, reason: 'The package violated our policy.'),
          'no-action-reverted',
        );
      },
    );

    testWithProfile(
      'appeal no action: upheld',
      fn: () async {
        final mc1 = await _prepare(apply: null);
        await _close(mc1.caseId);

        final mc = await _prepare(apply: null, appealCaseId: mc1.caseId);
        expect(await _close(mc.caseId), 'no-action-upheld');
      },
    );

    testWithProfile(
      'appeal moderation: revert',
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
        final mc1 = await _prepare(apply: true);
        await _close(mc1.caseId, reason: 'The package violated our policy.');

        final mc = await _prepare(apply: false, appealCaseId: mc1.caseId);
        expect(await _close(mc.caseId), 'moderation-reverted');
      },
    );

    testWithProfile(
      'appeal moderation: upheld',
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
        final mc1 = await _prepare(apply: true);
        await _close(mc1.caseId, reason: 'The package violated our policy.');

        final mc = await _prepare(apply: null, appealCaseId: mc1.caseId);
        expect(await _close(mc.caseId), 'moderation-upheld');
      },
    );
  });
}
