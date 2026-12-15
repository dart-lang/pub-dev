// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import '../../package/deletion_request_backend.dart';
import 'actions.dart';

/// Inspects a single package deletion request and its live validation state.
final packageDeletionRequestInfo = AdminAction(
  name: 'package-deletion-request-info',
  summary: 'Get details and validation status of a package deletion request.',
  description: '''
Loads a registered package deletion request and evaluates whether it can be
fulfilled (status, expiry, requester account and admin membership, package
visibility, 48-hour policy window at request time, and any versions added or
removed after submission).

The requester's free-text reason is not stored in the database; read it from
the corresponding `support@pub.dev` email (`Message-ID: <request>@pub.dev`).
''',
  options: {'request': 'The deletion request ID (required).'},
  invoke: (options) async {
    final requestId = options['request'];
    InvalidInputException.check(
      requestId != null && requestId.isNotEmpty,
      '`request` must be given.',
    );
    return await packageDeletionRequestBackend.getRequestInfo(requestId!);
  },
);
