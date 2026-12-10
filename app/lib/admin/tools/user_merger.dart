// Copyright (c) 2019, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:args/args.dart';
import 'package:clock/clock.dart';
import 'package:logging/logging.dart';
import 'package:pool/pool.dart';
import 'package:pub_dev/account/backend.dart';
import 'package:pub_dev/account/consent_backend.dart';
import 'package:pub_dev/account/like_backend.dart';
import 'package:pub_dev/account/models.dart';
import 'package:pub_dev/audit/backend.dart';
import 'package:pub_dev/audit/models.dart';
import 'package:pub_dev/database/database.dart';
import 'package:pub_dev/database/schema.dart';
import 'package:pub_dev/package/backend.dart';
import 'package:pub_dev/publisher/backend.dart';
import 'package:pub_dev/shared/datastore.dart';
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
  ..addOption('oauth-user-id', help: 'The specific OAuthUserId object to fix.')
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
    return 'Usage: dart user_merger.dart --oauth-user-id <id>\n'
        'Usage: dart user_merger.dart --from-user-id <id> --to-user-id <other-id>\n'
        '${_argParser.usage}';
  }

  concurrency = int.parse(argv['concurrency'] as String);
  final oauthUserId = argv['oauth-user-id'] as String?;
  final fromUserId = argv['from-user-id'] as String?;
  final toUserId = argv['to-user-id'] as String?;
  final userMerger = UserMerger(db: dbService, concurrency: concurrency);
  if (oauthUserId != null) {
    InvalidInputException.checkNull(fromUserId, 'fromUserId');
    InvalidInputException.checkNull(toUserId, 'toUserId');
    await userMerger.fixOAuthUserID(oauthUserId);
    return 'Fixed `oauthUserId`.';
  } else if (fromUserId != null && toUserId != null) {
    await userMerger.mergeUser(fromUserId, toUserId);
    return 'Merged `$fromUserId` into `$toUserId`.';
  } else {
    InvalidInputException.checkNull(fromUserId, 'fromUserId');
    InvalidInputException.checkNull(toUserId, 'toUserId');
    final count = await userMerger.fixAll();
    return 'Fixed $count `User` entities.';
  }
}

/// Utility class to merge user data.
/// Specifically for the case where a two [User] entities exists with the same [User.oauthUserId].
class UserMerger {
  final DatastoreDB _db;
  final int? _concurrency;
  final bool _omitEmailCheck;

  UserMerger({
    required DatastoreDB db,
    int? concurrency = 1,
    bool? omitEmailCheck,
  }) : _db = db,
       _concurrency = concurrency,
       _omitEmailCheck = omitEmailCheck ?? false;

  /// Fixes all OAuthUserID issues.
  Future<int> fixAll() async {
    final ids = await scanOauthUserIdsWithProblems();
    for (final id in ids) {
      await fixOAuthUserID(id);
    }
    return ids.length;
  }

  /// Returns the OAuth userIds that have more than one User.
  Future<List<String>> scanOauthUserIdsWithProblems() async {
    _logger.info('Scanning Users...');
    final query = _db.query<User>();
    final counts = <String, int>{};
    await for (final user in query.run()) {
      if (user.oauthUserId == null) continue;
      counts[user.oauthUserId!] = (counts[user.oauthUserId!] ?? 0) + 1;
    }
    final result = counts.keys.where((k) => counts[k]! > 1).toList();
    _logger.info('$result OAuthUserID with more than one User.');
    return result;
  }

  /// Runs user merging on the [oauthUserId] for each non-primary [User].
  Future<void> fixOAuthUserID(String oauthUserId) async {
    _logger.info('Fixing OAuthUserID=$oauthUserId');

    final query = _db.query<User>()..filter('oauthUserId =', oauthUserId);
    final users = await query.run().toList();
    _logger.info('Users: ${users.map((u) => u.userId).join(', ')}');

    final mapping = await _db.lookupValue<OAuthUserID>(
      _db.emptyKey.append(OAuthUserID, id: oauthUserId),
    );
    _logger.info('Primary User: ${mapping.userId}');
    if (!users.any((u) => u.userId == mapping.userId)) {
      throw StateError('Primary User is missing!');
    }

    // WARNING
    //
    // We only update user ids, we do not change e-mails.
    // The tool will NOT merge Users with non-matching e-mail addresses.
    if (!_omitEmailCheck) {
      for (int i = 1; i < users.length; i++) {
        if (users[0].email != users[i].email) {
          throw StateError(
            'User e-mail does not match: ${users[0].email} != ${users[i].email}',
          );
        }
      }
    }

    for (final user in users) {
      if (user.userId == mapping.userId) continue;
      await mergeUser(user.userId, mapping.userId);
    }
  }

  /// Migrates data for User merge.
  Future<void> mergeUser(String fromUserId, String toUserId) async {
    _logger.info('Merging User: $fromUserId -> $toUserId');
    // Making sure that both users exist in SQL (copied from Datastore if
    // needed).
    InvalidInputException.checkNotNull(
      await accountBackend.ensureUserInSql(fromUserId),
      'fromUser',
    );
    InvalidInputException.checkNotNull(
      await accountBackend.ensureUserInSql(toUserId),
      'toUser',
    );

    // Package
    final packageNames = await packageBackend
        .streamPackagesWhereUserIsUploader(fromUserId)
        .toList();
    await _processNamesConcurrently(packageNames, (String name) async {
      await packageBackend.updatePackageDraft(name, (p) {
        if (!p.containsUploader(fromUserId)) return false;
        p.removeUploader(fromUserId);
        p.addUploader(toUserId);
        return true;
      });
    });

    // PackageVersion
    final versionKeys = await primaryDatabase.withRetry(
      (db) => db.packageVersions
          .where((v) => v.uploader.equalsValue(fromUserId))
          .select((v) => (v.package, v.version))
          .fetch(),
    );
    await _processNamesConcurrently(versionKeys, ((String, String) key) async {
      final (package, version) = key;
      final changed = await primaryDatabase.transactWithRetry(
        serializable: true,
        (db) async {
          final pv = await packageBackend.lookupVersionDraft(
            db,
            package,
            version,
          );
          if (pv == null || pv.uploader != fromUserId) return false;
          pv.uploader = toUserId;
          // bump Package.updated, so the exports pick up the change
          final p = await packageBackend.lookupPackageDraft(db, package);
          if (p == null) return false;
          p.updated = clock.now().toUtc();
          await packageBackend.writePackageDraft(db, p);
          await packageBackend.writeVersionDraft(db, pv);
          return true;
        },
      );
      if (changed) {
        await packageBackend.mirrorPackageToDatastore(
          package,
          versions: [version],
        );
      }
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

    // AuditLogRecord: migrate the remaining Datastore entities to SQL first,
    // the user id replacement happens in SQL.
    await _processConcurrently(
      _db.query<AuditLogRecord>()..filter('agent =', fromUserId),
      (AuditLogRecord alr) async => await auditBackend.migrateToSql(alr),
    );
    await _processConcurrently(
      _db.query<AuditLogRecord>()..filter('users =', fromUserId),
      (AuditLogRecord alr) async => await auditBackend.migrateToSql(alr),
    );

    // AuditLogRecord: replace the user id in SQL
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

  Future<void> _processConcurrently<T extends Model>(
    Query<T> query,
    Future<void> Function(T) fn,
  ) async {
    final pool = Pool(_concurrency!);
    final futures = <Future>[];
    await for (final m in query.run()) {
      final f = pool.withResource(() => fn(m));
      futures.add(f);
    }
    await Future.wait(futures);
    await pool.close();
  }
}
