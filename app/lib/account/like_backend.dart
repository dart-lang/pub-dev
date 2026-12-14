// Copyright (c) 2022, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';

import 'package:clock/clock.dart';
import 'package:gcloud/service_scope.dart' as ss;
import 'package:logging/logging.dart';
import 'package:typed_sql/typed_sql.dart' hide AuthenticationException;

import '../database/database.dart';
import '../database/schema.dart';
import '../shared/exceptions.dart';
import '../shared/redis_cache.dart' show cache;

import 'backend.dart' show purgeAccountCache;
import 'models.dart';

final _logger = Logger('like_backend');

/// Sets the like backend service.
void registerLikeBackend(LikeBackend backend) =>
    ss.register(#_likeBackend, backend);

/// The active like backend service.
LikeBackend get likeBackend => ss.lookup(#_likeBackend) as LikeBackend;

/// Represents the backend for the like handling.
class LikeBackend {
  LikeBackend();

  /// Returns the [PackageLike] if [userId] likes [package], otherwise returns
  /// `null`.
  Future<PackageLike?> getPackageLikeStatus(
    String userId,
    String package,
  ) async {
    return await primaryDatabase.withRetry(
      (db) => db.packageLikes.byKey(userId, package).fetch(),
    );
  }

  /// Returns a list with [LikeData] of all the packages that the given
  ///  user's likes.
  Future<List<LikeData>> listPackageLikes(String userId) async {
    return (await cache.userPackageLikes(userId).get(() async {
      // TODO(zarah): Introduce pagination and/or migrate this to search.
      final rows = await primaryDatabase.withRetry(
        (db) => db.packageLikes
            .where((l) => l.userId.equalsValue(userId))
            .orderBy((l) => [(l.createdAt, Order.descending)])
            .limit(1000)
            .fetch(),
      );
      return rows
          .map(
            (r) => LikeData(
              userId: r.userId,
              package: r.package,
              created: r.createdAt,
            ),
          )
          .toList();
    }))!;
  }

  /// Likes the [package] for [userId].
  ///
  /// Returns the time of the like.
  Future<DateTime> likePackage(String userId, String package) async {
    final created = await primaryDatabase.transactWithRetry((db) async {
      if (await db.packages.byKey(package).fetch() == null) {
        throw NotFoundException.resource(package);
      }
      final inserted = await db.packageLikes
          .insertValue(
            userId: userId,
            package: package,
            createdAt: clock.now().toUtc(),
          )
          .onConflict(.primaryKey)
          .doNothing()
          .returnInserted()
          .executeAndFetch();
      if (inserted != null) {
        // Only the insert that created the row increments the count.
        await _updateLikesCount(db, package, 1);
        return inserted.createdAt;
      }
      // The like already existed. If a concurrent unlike removed it since,
      // the outcome is the same as if that unlike had run right after this
      // like, so there is nothing else to do.
      final existing = await db.packageLikes.byKey(userId, package).fetch();
      return existing?.createdAt ?? clock.now().toUtc();
    });
    await cache.packageView(package).purge();
    await purgeAccountCache(userId: userId);
    return created;
  }

  Future<void> unlikePackage(String userId, String package) async {
    await primaryDatabase.transactWithRetry((db) async {
      if (await db.packages.byKey(package).fetch() == null) {
        throw NotFoundException.resource(package);
      }
      await _deleteRow(db, userId, package);
    });
    await _afterRemove(userId, package);
  }

  Future<void> _deleteRow(
    Database<PrimarySchema> db,
    String userId,
    String package,
  ) async {
    final deleted = await db.packageLikes
        .where(
          (l) => l.userId.equalsValue(userId) & l.package.equalsValue(package),
        )
        .delete()
        .returnDeleted()
        .executeAndFetch();
    if (deleted.isNotEmpty) {
      await _updateLikesCount(db, package, -1);
    }
  }

  Future<void> _afterRemove(String userId, String package) async {
    await cache.packageView(package).purge();
    await purgeAccountCache(userId: userId);
  }

  /// Moves the likes of [fromUserId] to [toUserId], dropping duplicates.
  Future<void> transferLikes(String fromUserId, String toUserId) async {
    if (fromUserId == toUserId) return;
    final packages = await primaryDatabase.withRetry(
      (db) => db.packageLikes
          .where((l) => l.userId.equalsValue(fromUserId))
          .select((l) => (l.package,))
          .fetch(),
    );
    for (final package in packages) {
      final countChanged = await primaryDatabase.transactWithRetry((db) async {
        final deleted = await db.packageLikes
            .where(
              (l) =>
                  l.userId.equalsValue(fromUserId) &
                  l.package.equalsValue(package),
            )
            .delete()
            .returnDeleted()
            .executeAndFetch();
        if (deleted.isEmpty) return false;
        // The target user may have liked it concurrently: drop the duplicate.
        final inserted = await db.packageLikes
            .insertValue(
              userId: toUserId,
              package: package,
              createdAt: deleted.single.createdAt,
            )
            .onConflict(.primaryKey)
            .doNothing()
            .returnInserted()
            .executeAndFetch();
        if (inserted != null) return false;
        await _updateLikesCount(db, package, -1);
        return true;
      });
      if (countChanged) {
        await cache.packageView(package).purge();
      }
    }
    await purgeAccountCache(userId: fromUserId);
    await purgeAccountCache(userId: toUserId);
  }

  /// Adjusts `likesCount` of the SQL package row.
  Future<void> _updateLikesCount(
    Database<PrimarySchema> db,
    String package,
    int delta,
  ) async {
    await db.packages
        .where((p) => p.name.equalsValue(package))
        .update((p, set) => set(likesCount: p.likesCount + delta.asExpr))
        .execute();
  }

  /// Recalculates `packages.likesCount` from the like rows. Returns whether
  /// the SQL count was changed.
  Future<bool> reconcileLikesCount(String package) async {
    final changed = await primaryDatabase.transactWithRetry((db) async {
      final stored = await db.packages
          .byKey(package)
          .select((p) => (p.likesCount,))
          .fetch();
      if (stored == null) return false;
      final counted =
          await db.packageLikes
              .where((l) => l.package.equalsValue(package))
              .count()
              .fetch() ??
          0;
      if (stored == counted) return false;
      final updated = await db.packages
          .where(
            (p) =>
                p.name.equalsValue(package) & p.likesCount.equalsValue(stored),
          )
          .update((p, set) => set(likesCount: counted.asExpr))
          .returnUpdated()
          .executeAndFetch();
      if (updated.isEmpty) {
        _logger.info(
          'Skipped updating likes for package "$package": '
          'the count was changed concurrently.',
        );
        return false;
      }
      _logger.info(
        'Updated likes for package "$package" changing from $stored to '
        '$counted.',
      );
      return true;
    });
    if (changed) {
      await cache.packageView(package).purge();
    }
    return changed;
  }
}
