// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:clock/clock.dart';
import 'package:pub_dev/database/database.dart';
import 'package:pub_dev/database/schema.dart';
import 'package:typed_sql/typed_sql.dart';

/// Sets the role of the member [userId] of [publisherId] in SQL (adding the
/// member if missing), bumps the publisher.
Future<void> setPublisherMemberRole(
  String publisherId,
  String userId,
  String role,
) async {
  final now = clock.now().toUtc();
  await primaryDatabase.transactWithRetry((db) async {
    await db.publisherMembers
        .upsertValue(
          publisherId: publisherId,
          userId: userId,
          createdAt: now,
          updatedAt: now,
          role: role,
        )
        .execute();
    await db.publishers
        .byKey(publisherId)
        .update((_, set) => set(updatedAt: now.asExpr))
        .execute();
  });
}
