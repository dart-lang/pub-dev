// Copyright (c) 2024, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:pub_dev/admin/backend.dart';
import 'package:pub_dev/admin/models.dart';
import 'package:pub_dev/database/schema.dart' show ModerationCaseRowExt;
import 'package:pub_dev/shared/utils.dart';

import 'actions.dart';

final moderationCaseResolve = AdminAction(
  name: 'moderation-case-resolve',
  summary: 'Closes the moderation case and resolves a final status.',
  description: '''
Closes the moderation case and updates the status based on the actions logged on the case.
''',
  options: {
    'case': 'The caseId to be closed.',
    'status':
        'The resolved status of the case '
        '(optional, will be automatically inferred if absent). '
        'One of: ${ModerationStatus.resolveValues.join(', ')}.',
    'grounds':
        'The grounds for the moderation actions '
        '(if moderation action was taken). '
        'One of: ${ModerationGrounds.resolveValues.join(', ')}.',
    'violation':
        'The high-level category of the violation reason '
        '(if moderation action was taken). '
        'One of: ${ModerationViolation.violationValues.join(', ')}.',
    'reason':
        'The text from SOR statement sent to the user '
        '(if moderation action was taken).',
  },
  invoke: (options) async {
    final caseId = options['case'];
    InvalidInputException.check(
      caseId != null && caseId.isNotEmpty,
      'case must be given',
    );

    final status = options['status'];
    InvalidInputException.check(
      status == null ||
          (status != ModerationStatus.pending &&
              ModerationStatus.isValidStatus(status)),
      'invalid status',
    );

    final grounds = options['grounds']?.trimToNull() ?? ModerationGrounds.none;
    final violation =
        options['violation']?.trimToNull() ?? ModerationViolation.none;
    final reason = options['reason']?.trimToNull();

    final mc = await adminBackend.resolveModerationCase(
      caseId!,
      status: status,
      grounds: grounds,
      violation: violation,
      reason: reason,
    );
    final logs = await adminBackend.fetchModerationActionLogs(caseId);

    return mc.toDebugInfo(logs);
  },
);
