// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import '../../database/schema.dart';
import '../../package/deletion_request_backend.dart';
import 'actions.dart';

/// Lists registered package deletion requests.
final packageDeletionRequestList = AdminAction(
  name: 'package-deletion-request-list',
  summary: 'List package deletion requests.',
  description: '''
Lists authenticated package deletion requests submitted from the package admin
page, ordered newest first.

Use `package-deletion-request-info` to inspect live validation checks before
running `package-deletion-request-fulfill` or
`package-deletion-request-reject`.
''',
  options: {
    'status':
        'Optional status filter: '
        '${SupportRequestStatus.values.map((v) => '`$v`').join(' | ')}.',
    'package': 'Optional exact package name filter.',
    'include-expired':
        'Include expired requests not yet purged (`true` or `false`, default `false`).',
  },
  invoke: (options) async {
    final status = options['status'];
    final package = options['package'];
    final includeExpiredRaw = options['include-expired'];
    bool includeExpired = false;
    if (includeExpiredRaw != null) {
      InvalidInputException.checkAnyOf(includeExpiredRaw, 'include-expired', [
        'true',
        'false',
      ]);
      includeExpired = includeExpiredRaw == 'true';
    }
    final requests = await packageDeletionRequestBackend.listRequests(
      status: status,
      package: package,
      includeExpired: includeExpired,
    );
    return {'requests': requests};
  },
);
