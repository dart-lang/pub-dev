// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import '../../account/backend.dart';
import '../../package/deletion_request_backend.dart';
import '../../shared/configuration.dart';
import 'actions.dart';

/// Marks a pending package deletion request as rejected.
final packageDeletionRequestReject = AdminAction(
  name: 'package-deletion-request-reject',
  summary: 'Reject a pending package deletion request.',
  description: '''
Marks a pending package deletion request as `rejected` and records an audit log
entry, allowing package administrators to submit a future request if needed.

This action does not modify the package and does not send an email; send the
denial reply separately (using `in-reply-to` set to the request ID).
''',
  options: {
    'request': 'The deletion request ID (required).',
    'package': 'Expected package name, checked against the request (required).',
  },
  invoke: (options) async {
    final admin = await requireAuthenticatedAdmin(
      AdminPermission.removePackage,
    );
    final requestId = options['request'];
    InvalidInputException.check(
      requestId != null && requestId.isNotEmpty,
      '`request` must be given.',
    );
    final package = options['package'];
    InvalidInputException.check(
      package != null && package.isNotEmpty,
      '`package` must be given.',
    );
    return await packageDeletionRequestBackend.rejectRequest(
      requestId: requestId!,
      expectedPackage: package!,
      admin: admin,
    );
  },
);
