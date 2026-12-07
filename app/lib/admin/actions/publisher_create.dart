// Copyright (c) 2020, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:pub_dev/account/backend.dart';
import 'package:pub_dev/admin/actions/actions.dart';
import 'package:pub_dev/audit/models.dart';
import 'package:pub_dev/publisher/backend.dart';

final publisherCreate = AdminAction(
  name: 'publisher-create',
  options: {
    'publisher': 'name of publisher to create',
    'member-email': 'email of user to add',
  },
  summary:
      'Creates a new publisher <publisher> and adds <member-email> as the single member.',
  description: '''
Creates a new publisher <publisher> and adds <member-email> as the single member.

This should generally only be done with PM approval as it skips actual domain verification.
''',
  invoke: (args) async {
    final publisherId = args['publisher'];
    final userEmail = args['member-email'];
    if (publisherId == null) {
      throw InvalidInputException('Missing --publisher argument.');
    }
    if (userEmail == null) {
      throw InvalidInputException('Missing --member-email argument.');
    }
    final users = await accountBackend.lookupUsersByEmail(userEmail);
    if (users.isEmpty) {
      throw InvalidInputException('Unknown user: $userEmail');
    }
    if (users.length > 1) {
      throw InvalidInputException('more than one user: $userEmail');
    }
    final user = users.single;

    // Create the publisher
    final auditLogRecord = await AuditLogRecord.publisherCreated(
      userId: user.userId,
      userEmail: user.email,
      publisherId: publisherId,
    );
    final created = await publisherBackend.createPublisherWithAdmin(
      publisherId: publisherId,
      userId: user.userId,
      userEmail: user.email,
      auditLogRecord: auditLogRecord,
    );
    if (!created) {
      return {
        'message': 'Publisher already exists.',
        'publisherId': publisherId,
      };
    }
    return {
      'message': 'Publisher created.',
      'publisherId': publisherId,
      'member-email': userEmail,
    };
  },
);
