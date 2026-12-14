// Copyright (c) 2019, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:args/args.dart';
import 'package:logging/logging.dart';
import 'package:pool/pool.dart';
import 'package:pub_dev/account/backend.dart';
import 'package:pub_dev/account/consent_backend.dart';
import 'package:pub_dev/account/like_backend.dart';
import 'package:pub_dev/audit/backend.dart';
import 'package:pub_dev/database/database.dart';
import 'package:pub_dev/database/schema.dart';
import 'package:pub_dev/package/backend.dart';
import 'package:pub_dev/package/deletion_request_backend.dart';
import 'package:pub_dev/publisher/backend.dart';
import 'package:pub_dev/shared/exceptions.dart';
import 'package:typed_sql/typed_sql.dart' hide Query;

final _logger = Logger('user_merger');

final _argParser = ArgParser()
  ..addOption(
    'concurrency',
    abbr: 'c',
    defaultsTo: '10',
    help: 'Number of concurrent processing.',
  )
  ..addOption(
    'from-user-id',
    help: 'The User that will be removed. (must be in pair with to-user-id)',
  )
  ..addOption(
    'to-user-id',
    help: 'The User that will be extended. (must be in pair with from-user-id)',
  )
  ..addFlag('help', abbr: 'h', defaultsTo: false, help: 'Show help.');

int? concurrency;

Future<String> executeUserMergerTool(List<String> args) async {
  final argv = _argParser.parse(args);
  if (argv['help'] as bool) {
    return 'Usage: dart user_merger.dart --from-user-id <id> --to-user-id <other-id>\n'
        '${_argParser.usage}';
  }

  concurrency = int.parse(argv['concurrency'] as String);
  final fromUserId = argv['from-user-id'] as String?;
  final toUserId = argv['to-user-id'] as String?;
  final userMerger = UserMerger(concurrency: concurrency);
  InvalidInputException.checkNotNull(fromUserId, 'fromUserId');
  InvalidInputException.checkNotNull(toUserId, 'toUserId');
  await userMerger.mergeUser(fromUserId!, toUserId!);
  return 'Merged `$fromUserId` into `$toUserId`.';
}

/// Utility class to merge user data.
class UserMerger {
  final int? _concurrency;

  UserMerger({int? concurrency = 1}) : _concurrency = concurrency;

  /// Migrates data for User merge.
  Future<void> mergeUser(String fromUserId, String toUserId) async {
    _logger.info('Merging User: $fromUserId -> $toUserId');
    // Making sure that both users exist.
    InvalidInputException.checkNotNull(
      await accountBackend.fetchUserRow(fromUserId),
      'fromUser',
    );
    InvalidInputException.checkNotNull(
      await accountBackend.fetchUserRow(toUserId),
      'toUser',
    );

    // Package
    final packageNames = await packageBackend
        .streamPackagesWhereUserIsUploader(fromUserId)
        .toList();
    await _processNamesConcurrently(packageNames, (String name) async {
      await primaryDatabase.transactWithRetry(serializable: true, (db) async {
        final p = await db.packages.byKey(name).fetch();
        if (p == null) return;
        final uploaders = await packageBackend.lookupPackageUploadersInTx(
          db,
          name,
        );
        if (!uploaders.contains(fromUserId)) return;
        await packageBackend.setPackageUploaders(db, name, [
          ...uploaders.where((id) => id != fromUserId),
          toUserId,
        ]);
        await packageBackend.updatePackageInTx(db, p);
      });
    });

    // PackageTombstone
    await packageBackend.replaceUploaderInTombstones(fromUserId, toUserId);

    // PackageDeletionRequest
    await packageDeletionRequestBackend.replaceUserId(fromUserId, toUserId);

    // PackageVersion
    final versionKeys = await primaryDatabase.withRetry(
      (db) => db.packageVersions
          .where((v) => v.uploader.equalsValue(fromUserId))
          .select((v) => (v.package, v.version))
          .fetch(),
    );
    await _processNamesConcurrently(versionKeys, ((String, String) key) async {
      final (package, version) = key;
      await primaryDatabase.transactWithRetry(serializable: true, (db) async {
        final pv = await db.packageVersions.byKey(package, version).fetch();
        if (pv == null || pv.uploader != fromUserId) return;
        final p = await db.packages.byKey(package).fetch();
        if (p == null) return;
        await db.packageVersions
            .byKey(package, version)
            .update((_, set) => set(uploader: toUserId.asExpr))
            .execute();
        // bump Package.updated, so the exports pick up the change
        await packageBackend.updatePackageInTx(db, p);
      });
    });

    // Like
    await likeBackend.transferLikes(fromUserId, toUserId);

    // UserSession
    await primaryDatabase.transactWithRetry(serializable: true, (db) async {
      await db.userSessions
          .where((session) => session.userId.equalsValue(fromUserId))
          .update((_, set) => set(userId: toUserId.asExpr))
          .execute();
    });

    // Consent's fromUserId attribute
    await consentBackend.updateFromAgent(fromUserId, toUserId);

    // PublisherMember
    for (final publisherId in await publisherBackend.publisherIdsOfMember(
      fromUserId,
    )) {
      await publisherBackend.transferPublisherMember(
        publisherId,
        fromUserId,
        toUserId,
      );
    }

    // AuditLog: replace the user id in SQL
    await auditBackend.replaceUserIdInSqlRecords(fromUserId, toUserId);

    await accountBackend.mergeUserRows(fromUserId, toUserId);

    await purgeAccountCache(userId: fromUserId);
    await purgeAccountCache(userId: toUserId);
  }

  Future<void> _processNamesConcurrently<T>(
    List<T> items,
    Future<void> Function(T) fn,
  ) async {
    final pool = Pool(_concurrency!);
    final futures = <Future>[];
    for (final item in items) {
      futures.add(pool.withResource(() => fn(item)));
    }
    await Future.wait(futures);
    await pool.close();
  }
}
