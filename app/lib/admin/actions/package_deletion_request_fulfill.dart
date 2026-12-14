// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import '../../account/backend.dart';
import '../../package/deletion_request_backend.dart';
import '../../shared/configuration.dart';
import 'actions.dart';

/// Validates and fulfills a pending package deletion request.
final packageDeletionRequestFulfill = AdminAction(
  name: 'package-deletion-request-fulfill',
  summary: 'Validate and fulfill a pending package deletion request.',
  description: '''
Validates a registered package deletion request in a serializable transaction
and soft-deletes the requested package or versions (setting `isAdminDeleted`),
then marks the request `fulfilled` and records an audit log entry.

Validation checks:
- The request exists, matches `package` (and `versions` if supplied), is
  `pending`, and has not expired.
- The requester account is active (not deleted or moderated) and is an
  administrator of the package.
- For whole-package requests, no new visible versions appeared after the
  request was submitted.
- For version-scoped requests, every requested version is visible and at least
  one visible version is left afterward.

Deleted packages and versions are hidden from the public and purged after
2 months (reversible with `package-delete` / `package-version-delete` using
`state: false`). This action does not send an email; send the confirmation
reply separately (using `in-reply-to` set to the request ID).
''',
  options: {
    'request': 'The deletion request ID (required).',
    'package': 'Expected package name, checked against the request (required).',
    'versions':
        'Optional comma-separated list of expected versions, checked against '
        'the request. Must be omitted for whole-package requests.',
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
    final versionsRaw = options['versions'];
    final expectedVersions = versionsRaw?.split(',');
    return await packageDeletionRequestBackend.fulfillRequest(
      requestId: requestId!,
      expectedPackage: package!,
      expectedVersions: expectedVersions,
      admin: admin,
    );
  },
);
