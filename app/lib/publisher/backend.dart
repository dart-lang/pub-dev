// Copyright (c) 2019, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';

import 'package:_pub_shared/data/account_api.dart' as account_api;
import 'package:_pub_shared/data/publisher_api.dart' as api;
import 'package:clock/clock.dart';
import 'package:gcloud/service_scope.dart' as ss;
import 'package:logging/logging.dart';
import 'package:pub_dev/account/agent.dart';
import 'package:pub_dev/database/database.dart';
import 'package:pub_dev/database/schema.dart';
import 'package:typed_sql/typed_sql.dart';

import '../account/auth_provider.dart';
import '../account/backend.dart';
import '../account/consent_backend.dart';
import '../audit/backend.dart';
import '../audit/models.dart';
import '../frontend/request_context.dart';
import '../service/email/email_templates.dart';
import '../shared/datastore.dart';
import '../shared/exceptions.dart';
import '../shared/redis_cache.dart' show cache, EntryPurgeExt;
import 'domain_verifier.dart' show domainVerifier;
import 'models.dart';

final _logger = Logger('pub.publisher.backend');

// Sanity check that domains are:
//  - lowercase (because we want that in pub.dev)
//  - consist of a-z, 0-9 and dashes
// We do not care if they end in dash, as such domains can't be verified.
final _publisherIdRegExp = RegExp(r'^([a-z0-9-]{1,63}\.)+[a-z0-9-]{1,63}$');

/// Sanity check to limit publisherId length.
const maxPublisherIdLength = 64;

/// Sets the publisher backend service.
void registerPublisherBackend(PublisherBackend backend) =>
    ss.register(#_publisherBackend, backend);

/// The active publisher backend service.
PublisherBackend get publisherBackend =>
    ss.lookup(#_publisherBackend) as PublisherBackend;

/// Represents the backend for the publisher handling and related utilities.
class PublisherBackend {
  final DatastoreDB _db;

  PublisherBackend(this._db);

  /// Imports the [Publisher] and its [PublisherMember]s of [publisherId] from
  /// Datastore to SQL, only if the Datastore state is newer (e.g. written by an
  /// older release).
  ///
  /// Call this only right before a SQL write. If the [Publisher] is missing in
  /// Datastore, SQL is left unchanged.
  Future<void> mirrorPublisherToSql(String publisherId) async {
    final key = _publisherKey(publisherId);
    final publisher = await _db.lookupOrNull<Publisher>(key);
    if (publisher == null) return;
    final (current, currentMembers) = await primaryDatabase.withRetry((
      db,
    ) async {
      final row = await db.publishers.byKey(publisherId).fetch();
      final members = await db.publisherMembers
          .where((m) => m.publisherId.equalsValue(publisherId))
          .fetch();
      return (row, members);
    });
    final members = await _db
        .query<PublisherMember>(ancestorKey: key)
        .run()
        .toList();
    if (current != null) {
      if (current.updatedAt.isAfter(publisher.updated!)) return;
      if (current.updatedAt.isAtSameMomentAs(publisher.updated!) &&
          _sameMembers(currentMembers, members)) {
        return;
      }
    }
    await primaryDatabase.transactWithRetry((db) async {
      await _upsertPublisher(db, publisher, members);
    });
  }

  bool _sameMembers(List<PublisherMemberRow> rows, List<PublisherMember> ds) {
    if (rows.length != ds.length) return false;
    final byUserId = {for (final r in rows) r.userId: r};
    for (final m in ds) {
      final r = byUserId[m.userId];
      if (r == null ||
          r.role != m.role ||
          !r.updatedAt.isAtSameMomentAs(m.updated!)) {
        return false;
      }
    }
    return true;
  }

  /// Makes the Datastore [Publisher] and [PublisherMember]s of [publisherId]
  /// match the SQL rows (removing them if the SQL row is missing).
  ///
  /// Call it after the SQL write. A Datastore entity that is newer than the
  /// SQL snapshot is left untouched: it was either mirrored by a later write
  /// or written by the previous version, and [mirrorPublisherToSql] imports it.
  Future<void> mirrorPublisherToDatastore(String publisherId) async {
    final (row, rows) = await primaryDatabase.withRetry((db) async {
      // The publisher row and the members are read in separate statements,
      // retry until the publisher row did not change in between.
      for (var i = 0; ; i++) {
        final row = await db.publishers.byKey(publisherId).fetch();
        final members = await db.publisherMembers
            .where((m) => m.publisherId.equalsValue(publisherId))
            .fetch();
        final after = await db.publishers.byKey(publisherId).fetch();
        if (i >= 4 ||
            (row == null && after == null) ||
            (row != null &&
                after != null &&
                row.updatedAt.isAtSameMomentAs(after.updatedAt))) {
          return (row, members);
        }
      }
    });
    final key = _publisherKey(publisherId);
    await withRetryTransaction(_db, (tx) async {
      final entity = await tx.lookupOrNull<Publisher>(key);
      final entityMembers = await tx.query<PublisherMember>(key).run().toList();
      if (row == null) {
        if (entity != null) tx.delete(key);
        for (final m in entityMembers) {
          tx.delete(m.key);
        }
        return;
      }
      if (entity != null) {
        // Never regress Datastore with a stale SQL snapshot.
        if (entity.updated!.isAfter(row.updatedAt)) return;
        if (entity.updated!.isAtSameMomentAs(row.updatedAt) &&
            _sameMembers(rows, entityMembers)) {
          return;
        }
      }
      final p = entity ?? (Publisher()..parentKey = _db.emptyKey);
      p
        ..id = publisherId
        ..description = row.description
        ..websiteUrl = row.websiteUrl
        ..contactEmail = row.contactEmail
        ..created = row.createdAt
        ..updated = row.updatedAt
        ..isAbandoned = row.isAbandoned
        ..isModerated = row.isModerated
        ..moderatedAt = row.moderatedAt;
      final wanted = rows.map((r) => r.userId).toSet();
      tx.queueMutations(
        inserts: [
          p,
          for (final r in rows)
            PublisherMember()
              ..parentKey = key
              ..id = r.userId
              ..userId = r.userId
              ..created = r.createdAt
              ..updated = r.updatedAt
              ..role = r.role,
        ],
        deletes: [
          for (final m in entityMembers)
            if (!wanted.contains(m.userId)) m.key,
        ],
      );
    });
  }

  /// Imports the Datastore state into SQL, runs [fn] in a SQL transaction,
  /// and then mirrors the result to Datastore.
  Future<T> _writeSqlFirst<T>(
    String publisherId,
    Future<T> Function(Database<PrimarySchema> db) fn,
  ) async {
    await mirrorPublisherToSql(publisherId);
    final result = await primaryDatabase.transactWithRetry(fn);
    await mirrorPublisherToDatastore(publisherId);
    return result;
  }

  Key _publisherKey(String publisherId) =>
      _db.emptyKey.append(Publisher, id: publisherId);

  Future<PublisherRow?> _fetchPublisher(String publisherId) async {
    return await primaryDatabase.withRetry(
      (db) => db.publishers.byKey(publisherId).fetch(),
    );
  }

  /// Upserts the [p] row and syncs its [members].
  ///
  /// The existing row is overwritten only if it is not newer than [p]:
  /// concurrent calls may carry older snapshots, and they must not overwrite
  /// the newer state. The comparison is part of the upsert statement,
  /// so it is atomic with the write. Every change of a [PublisherMember] must
  /// bump [Publisher.updated], so that the members are guarded too.
  Future<void> _upsertPublisher(
    Database<PrimarySchema> db,
    Publisher p,
    List<PublisherMember> members,
  ) async {
    await db.publishers
        .insertValue(
          publisherId: p.publisherId,
          description: p.description,
          websiteUrl: p.websiteUrl,
          contactEmail: p.contactEmail,
          createdAt: p.created!,
          updatedAt: p.updated!,
          isAbandoned: p.isAbandoned,
          isModerated: p.isModerated,
          moderatedAt: p.moderatedAt,
        )
        .onConflict(.primaryKey)
        .update(
          (row, excluded, set) => set(
            description: excluded.description,
            websiteUrl: excluded.websiteUrl,
            contactEmail: excluded.contactEmail,
            createdAt: excluded.createdAt,
            updatedAt: excluded.updatedAt,
            isAbandoned: excluded.isAbandoned,
            isModerated: excluded.isModerated,
            moderatedAt: excluded.moderatedAt,
          ),
        )
        .where(
          (row, excluded) => row.updatedAt.isAfter(excluded.updatedAt).not(),
        )
        .execute();
    // The row is either written by this call (and locked by this transaction),
    // or it was newer: in the latter case the members must not be touched.
    final current = await db.publishers.byKey(p.publisherId).fetch();
    if (current == null || current.updatedAt.isAfter(p.updated!)) {
      return;
    }
    await _syncPublisherMembers(db, p.publisherId, members);
  }

  /// Makes the member rows of [publisherId] match [members].
  ///
  /// Must run after the publisher row is written, because of the foreign key.
  Future<void> _syncPublisherMembers(
    Database<PrimarySchema> db,
    String publisherId,
    List<PublisherMember> members,
  ) async {
    for (final m in members) {
      await db.publisherMembers
          .upsertValue(
            publisherId: publisherId,
            userId: m.userId!,
            createdAt: m.created!,
            updatedAt: m.updated!,
            role: m.role!,
          )
          .execute();
    }
    final wanted = members.map((m) => m.userId!).toSet();
    final existing = await db.publisherMembers
        .where((m) => m.publisherId.equalsValue(publisherId))
        .select((m) => (m.userId,))
        .fetch();
    for (final userId in existing) {
      if (!wanted.contains(userId)) {
        await db.publisherMembers.delete(publisherId, userId).execute();
      }
    }
  }

  /// Reconciles Datastore with SQL.
  ///
  /// During rollout the previous version may still write to Datastore first,
  /// so this never discards Datastore state that is newer than SQL or that has
  /// no SQL row yet:
  /// - Datastore entities newer than their SQL row are imported into SQL.
  /// - Datastore entities without a SQL row are skipped (and logged).
  /// - Datastore entities older than their SQL row are rewritten.
  /// - SQL rows without a Datastore entity are written to Datastore.
  Future<int> syncPublishersToDatastore() async {
    var count = 0;
    final sqlState = <String, DateTime>{};
    final rows = await primaryDatabase.withRetry(
      (db) => db.publishers.select((p) => (p.publisherId, p.updatedAt)).fetch(),
    );
    for (final (publisherId, updatedAt) in rows) {
      sqlState[publisherId] = updatedAt;
    }
    await for (final p in _db.query<Publisher>().run()) {
      final sqlUpdatedAt = sqlState.remove(p.publisherId);
      if (sqlUpdatedAt == null) {
        _logger.warning(
          'Skipping Datastore publisher without SQL row: ${p.publisherId}',
        );
        continue;
      }
      if (sqlUpdatedAt.isAtSameMomentAs(p.updated!)) continue;
      if (p.updated!.isAfter(sqlUpdatedAt)) {
        await mirrorPublisherToSql(p.publisherId);
      } else {
        await mirrorPublisherToDatastore(p.publisherId);
      }
      count++;
    }
    // The remaining entries have no matching Datastore entity.
    for (final id in sqlState.keys) {
      await mirrorPublisherToDatastore(id);
      count++;
    }
    return count;
  }

  /// Returns the cached publisher status.
  Future<PublisherStatus> getPublisherStatus(String publisherId) async {
    final status = await cache.publisherStatus(publisherId).get(() async {
      final p = await _fetchPublisher(publisherId);
      return p?.status ?? PublisherStatus.missing;
    });
    return status!;
  }

  /// Loads a [PublisherRow] or `null` if there is no such publisher.
  Future<PublisherRow?> lookupPublisher(String publisherId) async {
    checkPublisherIdParam(publisherId);
    return await _fetchPublisher(publisherId);
  }

  /// Loads a [PublisherRow] or `null` if there is no such publisher,
  /// or if the publisher is not listed / visible.
  Future<PublisherRow?> getListedPublisher(String publisherId) async {
    final p = await lookupPublisher(publisherId);
    return p == null || p.isUnlisted ? null : p;
  }

  /// List publishers (in no specific order, it will be listed by their
  /// `publisherId` alphabetically).
  Future<PublisherPage> listPublishers() async {
    return (await cache.allPublishersPage().get(() async {
      final sw = Stopwatch()..start();
      final rows = await primaryDatabase.withRetry(
        (db) => db.publishers
            .where(
              (p) =>
                  p.isAbandoned.equalsValue(false) &
                  p.isModerated.equalsValue(false),
            )
            .orderBy((p) => [(p.publisherId, Order.ascending)])
            .select((p) => (p.publisherId, p.createdAt))
            .fetch(),
      );
      final publishers = rows
          .map((r) => PublisherSummary(publisherId: r.$1, created: r.$2))
          .toList();
      sw.stop();
      if (sw.elapsed.inSeconds > 10) {
        // When this is triggered, we should split the single list of publishers
        // to pages and adjust the uses of this method:
        // - sitemap-2.txt
        // - /publishers page
        _logger.shout('Querying all publishers takes more than 10 seconds.');
      }
      return PublisherPage(publishers: publishers);
    }))!;
  }

  /// List all publishers where the [userId] is a member.
  Future<PublisherPage> listPublishersForUser(String userId) async {
    return (await cache.publisherPage(userId).get(() async {
      final rows = await primaryDatabase.withRetry(
        (db) => db.publisherMembers
            .where((m) => m.userId.equalsValue(userId))
            .join(db.publishers)
            .on((m, p) => m.publisherId.equals(p.publisherId))
            .orderBy((m, p) => [(p.publisherId, Order.ascending)])
            .select(
              (m, p) =>
                  (p.publisherId, p.createdAt, p.isAbandoned, p.isModerated),
            )
            .fetch(),
      );
      if (rows.length > 100) {
        // When this is triggered, we should split the single list of publishers
        // to pages and adjust the uses of this method:
        // - list of publishers on package admin page
        // - /my-publishers page
        // - search using this for query parameters
        _logger.shout('A user has more than 100 publishers.');
      }
      return PublisherPage(
        publishers: rows
            .where((r) => !r.$3 && !r.$4)
            .map((r) => PublisherSummary(publisherId: r.$1, created: r.$2))
            .toList(),
      );
    }))!;
  }

  /// Loads the [PublisherMemberRow] for [userId] (or returns null if it does
  /// not exists).
  Future<PublisherMemberRow?> getPublisherMember(
    String publisherId,
    String userId,
  ) async {
    ArgumentError.checkNotNull(userId, 'userId');
    return await primaryDatabase.withRetry(
      (db) => db.publisherMembers.byKey(publisherId, userId).fetch(),
    );
  }

  /// Whether the User [userId] has admin permissions on the publisher.
  Future<bool> isMemberAdmin(PublisherRow publisher, String? userId) async {
    if (publisher.isModerated) return false;
    if (userId == null) return false;
    final member = await getPublisherMember(publisher.publisherId, userId);
    if (member == null) return false;
    return member.role == PublisherMemberRole.admin;
  }

  /// Whether the User [userId] has admin permissions on the publisher
  /// [publisherId].
  ///
  /// A SQL denial is final, a SQL grant is double-checked against the
  /// Datastore entities.
  Future<bool> isMemberAdminById(String publisherId, String userId) async {
    final publisher = await lookupPublisher(publisherId);
    if (publisher == null || publisher.isUnlisted) return false;
    if (!await isMemberAdmin(publisher, userId)) return false;
    final key = _publisherKey(publisherId);
    final entity = await _db.lookupOrNull<Publisher>(key);
    if (entity == null || entity.isUnlisted) return false;
    final member = await _db.lookupOrNull<PublisherMember>(
      key.append(PublisherMember, id: userId),
    );
    return member != null && member.role == PublisherMemberRole.admin;
  }

  /// Create publisher.
  Future<api.PublisherInfo> createPublisher(String publisherId) async {
    checkPublisherIdParam(publisherId);
    final authenticatedUser = await requireAuthenticatedWebUser();
    final user = authenticatedUser.user;
    InvalidInputException.checkMatchPattern(
      publisherId,
      'publisherId',
      _publisherIdRegExp,
    );
    InvalidInputException.checkStringLength(
      publisherId,
      'publisherId',
      maximum: maxPublisherIdLength, // Some upper limit for sanity.
    );
    String? accessToken;
    final session = await accountBackend.lookupValidUserSession(
      requestContext.sessionData!.sessionId,
    );
    final grantedScopes =
        session?.grantedScopes?.split(' ') ?? const <String>[];
    if (grantedScopes.contains(webmasterScope)) {
      accessToken = session?.accessToken;
    } else {
      final goUrl = Uri(
        path: '/create-publisher',
        queryParameters: {'domain': publisherId},
      ).toString();
      final locationUrl = Uri(
        path: '/sign-in',
        queryParameters: {'go': goUrl, 'scope': webmasterScope},
      ).toString();
      throw ScopeNeededException(
        message: 'Please authorize access to Google Search Console.',
        location: locationUrl,
      );
    }

    InvalidInputException.checkNotNull(accessToken, 'accessToken');
    InvalidInputException.checkStringLength(
      accessToken!,
      'accessToken',
      minimum: 1,
      maximum: 4096,
    );

    // Verify ownership of domain.
    final isOwner = await domainVerifier.verifyDomainOwnership(
      publisherId,
      accessToken,
    );
    if (!isOwner) {
      throw AuthorizationException.userIsNotDomainOwner(publisherId);
    }

    // Create the publisher
    final auditLogRecord = await AuditLogRecord.publisherCreated(
      userId: user.userId,
      userEmail: user.email,
      publisherId: publisherId,
    );
    await createPublisherWithAdmin(
      publisherId: publisherId,
      userId: user.userId,
      userEmail: user.email,
      auditLogRecord: auditLogRecord,
    );
    await purgeAccountCache(userId: user.userId);
    await cache.allPublishersPage().purge();

    // Return publisher as it was created
    final p = await primaryDatabase.withRetry(
      (db) => db.publishers.byKey(publisherId).fetch(),
    );
    return _asPublisherInfo(p!);
  }

  /// Creates the publisher with [userId] as its first admin member.
  ///
  /// Idempotent: returns `false` if an identical publisher already exists.
  Future<bool> createPublisherWithAdmin({
    required String publisherId,
    required String userId,
    required String? userEmail,
    required AuditLogRecord auditLogRecord,
  }) async {
    final now = clock.now().toUtc();
    final created = await _writeSqlFirst(publisherId, (db) async {
      final p = await db.publishers.byKey(publisherId).fetch();
      if (p != null) {
        // Check that publisher is the same as what we would create.
        if (p.createdAt.isBefore(now.subtract(Duration(minutes: 10))) ||
            p.updatedAt.isBefore(now.subtract(Duration(minutes: 10))) ||
            p.contactEmail != userEmail ||
            p.description != '' ||
            p.websiteUrl != _publisherWebsite(publisherId)) {
          throw ConflictException.publisherAlreadyExists(publisherId);
        }
        // Avoid creating the same publisher again, this end-point is idempotent
        // if we just do nothing here.
        return false;
      }
      await db.publishers
          .insertValue(
            publisherId: publisherId,
            description: '',
            websiteUrl: _publisherWebsite(publisherId),
            contactEmail: userEmail,
            createdAt: now,
            updatedAt: now,
            isAbandoned: false,
            isModerated: false,
            moderatedAt: null,
          )
          .execute();
      await db.publisherMembers
          .insertValue(
            publisherId: publisherId,
            userId: userId,
            createdAt: now,
            updatedAt: now,
            role: PublisherMemberRole.admin,
          )
          .execute();
      await auditBackend.upsertIntoSql(db, auditLogRecord);
      return true;
    });
    return created;
  }

  /// Gets the publisher data
  Future<api.PublisherInfo> getPublisherInfo(String publisherId) async {
    checkPublisherIdParam(publisherId);
    final p = await getListedPublisher(publisherId);
    if (p == null) {
      throw NotFoundException('Publisher $publisherId does not exists.');
    }
    return _asPublisherInfo(p);
  }

  /// Updates the publisher data.
  ///
  /// Handles: `PUT /api/publishers/<publisherId>`
  Future<api.PublisherInfo> updatePublisher(
    String publisherId,
    api.UpdatePublisherRequest update,
  ) async {
    checkPublisherIdParam(publisherId);
    // limit length, if not null
    if (update.description != null) {
      InvalidInputException.checkStringLength(
        update.description,
        'description',
        maximum: 4096,
      );
    }
    if (update.websiteUrl != null) {
      InvalidInputException.checkStringLength(
        update.websiteUrl,
        'websiteUrl',
        maximum: 256,
      );
    }
    if (update.contactEmail != null) {
      InvalidInputException.checkStringLength(
        update.contactEmail,
        'contactEmail',
        maximum: 256,
      );
    }
    final authenticatedUser = await requireAuthenticatedWebUser();
    final user = authenticatedUser.user;
    final publisher = await requirePublisherAdmin(publisherId, user.userId);
    final auditLogRecord = await AuditLogRecord.publisherUpdated(
      userId: user.userId,
      userEmail: user.email,
      publisherId: publisherId,
    );

    // If websiteUrl has changed, check that it's under the [publisherId] domain.
    if (update.websiteUrl != null &&
        publisher.websiteUrl != update.websiteUrl) {
      final parsedUrl = Uri.tryParse(update.websiteUrl!);
      final isValid = parsedUrl != null && parsedUrl.isAbsolute;
      InvalidInputException.check(isValid, 'Not a valid URL.');
      InvalidInputException.check(
        parsedUrl!.scheme == 'https',
        '"scheme" must be `https`',
      );

      InvalidInputException.check(
        parsedUrl.toString() == update.websiteUrl,
        'The parsed URL does not match its original form.',
      );
    }

    // If contactEmail has changed, check that it's one of the admin's, and
    // if it matches an admin, set it directly, otherwise send an invite.
    String? newContactEmail;
    var inviteContactEmail = false;
    if (update.contactEmail != null &&
        update.contactEmail != publisher.contactEmail) {
      InvalidInputException.checkStringLength(
        update.contactEmail,
        'email',
        maximum: 4096,
      );
      InvalidInputException.check(
        isValidEmail(update.contactEmail!),
        'Invalid email: `${update.contactEmail}`',
      );

      final usersByEmail = await accountBackend.lookupUsersByEmail(
        update.contactEmail!,
      );
      for (final user in usersByEmail) {
        if (await isMemberAdmin(publisher, user.userId)) {
          newContactEmail = update.contactEmail;
          break;
        }
      }
      inviteContactEmail = newContactEmail == null;
    }

    final updated = await _writeSqlFirst(publisherId, (db) async {
      final row = await db.publishers
          .byKey(publisherId)
          .update(
            (p, set) => set(
              // Unchanged fields keep their column value: `publisher` is a
              // snapshot, writing it could revert concurrent updates.
              description: update.description == null
                  ? p.description
                  : update.description!.asExpr,
              websiteUrl: update.websiteUrl == null
                  ? p.websiteUrl
                  : update.websiteUrl!.asExpr,
              contactEmail: newContactEmail == null
                  ? p.contactEmail
                  : newContactEmail.asExpr,
              updatedAt: clock.now().toUtc().asExpr,
            ),
          )
          .returnUpdated()
          .executeAndFetch();
      if (row == null) {
        throw NotFoundException('Publisher $publisherId does not exists.');
      }
      await auditBackend.upsertIntoSql(db, auditLogRecord);
      return row;
    });
    if (inviteContactEmail) {
      await consentBackend.invitePublisherContact(
        publisherId: publisherId,
        contactEmail: update.contactEmail!,
      );
    }
    await purgePublisherCache(publisherId);
    return _asPublisherInfo(updated);
  }

  /// Updates the contact email field of the publisher using a verified e-mail.
  Future updateContactWithVerifiedEmail(
    String publisherId,
    String contactEmail, {
    required String consentRequestFromAgent,
  }) async {
    checkPublisherIdParam(publisherId);
    if (consentRequestFromAgent != KnownAgents.pubSupport) {
      await requirePublisherAdmin(publisherId, consentRequestFromAgent);
    }
    final authenticatedUser = await requireAuthenticatedWebUser();
    final user = authenticatedUser.user;
    InvalidInputException.check(
      isValidEmail(contactEmail),
      'Invalid email: `$contactEmail`',
    );

    final auditLogRecord = await AuditLogRecord.publisherContactInviteAccepted(
      userId: user.userId,
      userEmail: user.email,
      publisherId: publisherId,
      contactEmail: contactEmail,
    );
    await _writeSqlFirst(publisherId, (db) async {
      final row = await db.publishers
          .byKey(publisherId)
          .update(
            (_, set) => set(
              contactEmail: contactEmail.asExpr,
              updatedAt: clock.now().toUtc().asExpr,
            ),
          )
          .returnUpdated()
          .executeAndFetch();
      if (row == null) {
        throw NotFoundException('Publisher $publisherId does not exists.');
      }
      await auditBackend.upsertIntoSql(db, auditLogRecord);
    });
  }

  /// Invites a user to become a publisher admin.
  Future<account_api.InviteStatus> invitePublisherMember(
    String publisherId,
    api.InviteMemberRequest invite,
  ) async {
    checkPublisherIdParam(publisherId);
    final authenticatedAgent = await requireAuthenticatedWebUser();
    await requirePublisherAdmin(publisherId, authenticatedAgent.userId);

    await verifyPublisherMemberInvite(publisherId, invite);
    return await consentBackend.invitePublisherMember(
      authenticatedAgent: authenticatedAgent,
      publisherId: publisherId,
      invitedUserEmail: invite.email,
    );
  }

  /// Verifies if the publisher member invite is valid and throws if the invited
  /// email is already a member.
  Future<void> verifyPublisherMemberInvite(
    String publisherId,
    api.InviteMemberRequest invite,
  ) async {
    InvalidInputException.checkNotNull(invite.email, 'email');
    InvalidInputException.checkStringLength(
      invite.email,
      'email',
      maximum: 4096,
    );
    InvalidInputException.check(
      isValidEmail(invite.email),
      'Invalid email: `${invite.email}`',
    );

    final usersByEmail = await accountBackend.lookupUsersByEmail(invite.email);
    if (usersByEmail.isNotEmpty) {
      final members = await primaryDatabase.withRetry((db) async {
        final rows = <PublisherMemberRow>[];
        for (final u in usersByEmail) {
          final row = await db.publisherMembers
              .byKey(publisherId, u.userId)
              .fetch();
          if (row != null) rows.add(row);
        }
        return rows;
      });
      for (final m in members) {
        final email = await accountBackend.getEmailOfUserId(m.userId);
        InvalidInputException.check(
          email != invite.email,
          'User is already a member.',
        );
      }
    }
  }

  /// List the members of a publishers.
  Future<List<api.PublisherMember>> listPublisherMembers(
    String publisherId,
  ) async {
    checkPublisherIdParam(publisherId);
    // TODO: add caching
    final rows = await _listMemberRows(publisherId);
    final members = <api.PublisherMember>[];
    for (final pm in rows) {
      members.add(await _asPublisherMember(pm));
    }
    return members;
  }

  /// List the members of a publishers
  ///
  /// Handles: `GET /api/publishers/<publisherId>/members`
  Future<api.PublisherMembers> handleListPublisherMembers(
    String publisherId,
  ) async {
    checkPublisherIdParam(publisherId);
    final user = await requireAuthenticatedWebUser();
    await requirePublisherAdmin(publisherId, user.userId);
    return api.PublisherMembers(
      members: await listPublisherMembers(publisherId),
    );
  }

  Future<List<PublisherMemberRow>> _listMemberRows(String publisherId) async {
    return await primaryDatabase.withRetry(
      (db) => db.publisherMembers
          .where((m) => m.publisherId.equalsValue(publisherId))
          .fetch(),
    );
  }

  /// The list of email addresses of the members with admin roles. The list
  /// should be used to notify admins on upload events.
  Future<List<String?>> getAdminMemberEmails(String publisherId) async {
    checkPublisherIdParam(publisherId);
    final userIds = (await _listMemberRows(
      publisherId,
    )).map((m) => m.userId).toList();
    return await accountBackend.getEmailsOfUserIds(userIds);
  }

  /// Returns the membership info of a user.
  Future<api.PublisherMember> publisherMemberInfo(
    String publisherId,
    String userId,
  ) async {
    checkPublisherIdParam(publisherId);
    final user = await requireAuthenticatedWebUser();
    await requirePublisherAdmin(publisherId, user.userId);
    final pm = await getPublisherMember(publisherId, userId);
    if (pm == null) {
      throw NotFoundException.resource('member: $userId');
    }
    return await _asPublisherMember(pm);
  }

  /// Updates the membership info of a user.
  Future<api.PublisherMember> updatePublisherMember(
    String publisherId,
    String userId,
    api.UpdatePublisherMemberRequest update,
  ) async {
    checkPublisherIdParam(publisherId);
    final user = await requireAuthenticatedWebUser();
    await requirePublisherAdmin(publisherId, user.userId);
    final updated = await _writeSqlFirst(publisherId, (db) async {
      final pm = await db.publisherMembers.byKey(publisherId, userId).fetch();
      if (pm == null) {
        throw NotFoundException.resource('member: $userId');
      }
      if (update.role == null || update.role == pm.role) {
        return pm;
      }
      // user is not allowed to update their own role
      if (userId == user.userId) {
        throw ConflictException.cantUpdateOwnRole();
      }
      // role needs to be from the allowed set of values
      InvalidInputException.checkAnyOf(
        update.role,
        'role',
        PublisherMemberRole.values,
      );
      final now = clock.now().toUtc();
      final member = await db.publisherMembers
          .byKey(publisherId, userId)
          .update(
            (_, set) => set(role: update.role!.asExpr, updatedAt: now.asExpr),
          )
          .returnUpdated()
          .executeAndFetch();
      // bump the publisher too (stale write detection)
      await _bumpPublisher(db, publisherId, now);
      return member!;
    });
    await purgePublisherCache(publisherId);
    await purgeAccountCache(userId: userId);
    return await _asPublisherMember(updated);
  }

  /// Deletes a publisher's member.
  Future<void> deletePublisherMember(String publisherId, String userId) async {
    checkPublisherIdParam(publisherId);
    final authenticatedUser = await requireAuthenticatedWebUser();
    final user = authenticatedUser.user;
    await requirePublisherAdmin(publisherId, user.userId);
    if (userId == user.userId) {
      throw ConflictException.cantUpdateSelf();
    }

    final memberEmail = await accountBackend.getEmailOfUserId(userId);
    final auditLogRecord = await AuditLogRecord.publisherMemberRemoved(
      publisherId: publisherId,
      activeUserId: user.userId,
      activeUserEmail: user.email,
      memberToRemoveId: userId,
      memberToRemoveEmail: memberEmail,
    );
    await _writeSqlFirst(publisherId, (db) async {
      final pm = await db.publisherMembers.byKey(publisherId, userId).fetch();
      if (pm == null) return;
      // bump the publisher (stale write detection)
      await _bumpPublisher(db, publisherId, clock.now().toUtc());
      await db.publisherMembers.delete(publisherId, userId).execute();
      await auditBackend.upsertIntoSql(db, auditLogRecord);
    });
    await purgePublisherCache(publisherId);
    await purgeAccountCache(userId: userId);
  }

  /// A callback from consent backend, when a consent is granted.
  /// Note: this will be retried when transaction fails due race conditions.
  Future<void> inviteConsentGranted(
    String publisherId,
    String userId, {
    required String consentRequestFromAgent,
  }) async {
    checkPublisherIdParam(publisherId);
    if (consentRequestFromAgent != KnownAgents.pubSupport) {
      await requirePublisherAdmin(publisherId, consentRequestFromAgent);
    }
    final user = await accountBackend.lookupUserById(userId);
    final auditLogRecord = await AuditLogRecord.publisherMemberInviteAccepted(
      userId: user!.userId,
      userEmail: user.email,
      publisherId: publisherId,
    );
    await _writeSqlFirst(publisherId, (db) async {
      final member = await db.publisherMembers
          .byKey(publisherId, userId)
          .fetch();
      if (member != null) return;
      final now = clock.now().toUtc();
      // bump the publisher (stale write detection)
      await _bumpPublisher(db, publisherId, now);
      await db.publisherMembers
          .insertValue(
            publisherId: publisherId,
            userId: userId,
            createdAt: now,
            updatedAt: now,
            role: PublisherMemberRole.admin,
          )
          .execute();
      await auditBackend.upsertIntoSql(db, auditLogRecord);
    });
    await purgePublisherCache(publisherId);
    await purgeAccountCache(userId: userId);
  }

  /// Sets `updatedAt`: every change of a publisher or its members must call
  /// this, the mirrors use it to detect stale writes.
  Future<void> _bumpPublisher(
    Database<PrimarySchema> db,
    String publisherId,
    DateTime now,
  ) async {
    final row = await db.publishers
        .byKey(publisherId)
        .update((_, set) => set(updatedAt: now.asExpr))
        .returnUpdated()
        .executeAndFetch();
    if (row == null) {
      throw NotFoundException('Publisher $publisherId does not exists.');
    }
  }

  Future<PublisherRow> setPublisherModerated(
    String publisherId, {
    required bool isModerated,
  }) async {
    return await _writeSqlFirst(publisherId, (db) async {
      final now = clock.now().toUtc();
      final DateTime? moderatedAt = isModerated ? now : null;
      final row = await db.publishers
          .byKey(publisherId)
          .update(
            (_, set) => set(
              isModerated: isModerated.asExpr,
              moderatedAt: moderatedAt.asExpr,
              updatedAt: now.asExpr,
            ),
          )
          .returnUpdated()
          .executeAndFetch();
      if (row == null) {
        throw NotFoundException('Publisher $publisherId does not exists.');
      }
      return row;
    });
  }

  /// Deletes the publisher and returns the `userId`s of its removed members.
  Future<List<String>> deletePublisher(String publisherId) async {
    return await _writeSqlFirst(publisherId, (db) async {
      final userIds =
          (await db.publisherMembers
                  .where((m) => m.publisherId.equalsValue(publisherId))
                  .select((m) => (m.userId,))
                  .fetch())
              .toList();
      // members are removed by the foreign key cascade
      await db.publishers.delete(publisherId).execute();
      return userIds;
    });
  }

  Future<List<String>> publisherIdsOfMember(String userId) async {
    return await primaryDatabase.withRetry(
      (db) async =>
          (await db.publisherMembers
                  .where((m) => m.userId.equalsValue(userId))
                  .select((m) => (m.publisherId,))
                  .fetch())
              .toList(),
    );
  }

  Future<void> transferPublisherMember(
    String publisherId,
    String fromUserId,
    String toUserId,
  ) async {
    await _writeSqlFirst(publisherId, (db) async {
      final from = await db.publisherMembers
          .byKey(publisherId, fromUserId)
          .fetch();
      if (from == null) return;
      final now = clock.now().toUtc();
      // bump the publisher (stale write detection)
      await _bumpPublisher(db, publisherId, now);
      await db.publisherMembers.delete(publisherId, fromUserId).execute();
      await db.publisherMembers
          .upsertValue(
            publisherId: publisherId,
            userId: toUserId,
            createdAt: from.createdAt,
            updatedAt: now,
            role: from.role,
          )
          .execute();
    });
  }

  /// Removes the member [user] of a deleted account.
  ///
  /// If no members remain, the publisher is marked as abandoned. Otherwise a
  /// contact email of the removed user is replaced with the one of the most
  /// senior remaining member (admins first).
  ///
  /// Returns `true` if the publisher has been abandoned.
  Future<bool> removeMemberOfDeletedUser(
    String publisherId,
    UserRow user,
  ) async {
    return await _writeSqlFirst(publisherId, (db) async {
      final p = await db.publishers.byKey(publisherId).fetch();
      if (p == null) return false;
      final members =
          (await db.publisherMembers
                  .where((m) => m.publisherId.equalsValue(publisherId))
                  .fetch())
              .where((m) => m.userId != user.userId)
              .toList();
      // sort admins in the front, and on equal level sort by created time
      members.sort((a, b) {
        if (a.role == b.role) return a.createdAt.compareTo(b.createdAt);
        if (a.role == PublisherMemberRole.admin) return -1;
        if (b.role == PublisherMemberRole.admin) return 1;
        return a.createdAt.compareTo(b.createdAt);
      });
      final seniorMember = members.firstOrNull;
      // TODO: consider deleting Publisher if there are no other references to it
      final abandoned = seniorMember == null;
      String? contactEmail = p.contactEmail;
      if (abandoned) {
        contactEmail = null;
      } else if (p.contactEmail == user.email) {
        final seniorUser = await accountBackend.lookupUserById(
          seniorMember.userId,
        );
        if (seniorUser == null) {
          throw NotFoundException.resource('user: ${seniorMember.userId}');
        }
        contactEmail = seniorUser.email;
      }
      await db.publishers
          .byKey(publisherId)
          .update(
            (_, set) => set(
              // bump the publisher (stale write detection)
              updatedAt: clock.now().toUtc().asExpr,
              isAbandoned: (abandoned || p.isAbandoned).asExpr,
              contactEmail: contactEmail.asExpr,
            ),
          )
          .execute();
      await db.publisherMembers.delete(publisherId, user.userId).execute();
      return abandoned;
    });
  }

  Future<api.PublisherMember> _asPublisherMember(PublisherMemberRow pm) async {
    return api.PublisherMember(
      userId: pm.userId,
      role: pm.role,
      email: (await accountBackend.getEmailOfUserId(pm.userId))!,
    );
  }
}

api.PublisherInfo _asPublisherInfo(PublisherRow p) => api.PublisherInfo(
  description: p.description,
  websiteUrl: p.websiteUrl,
  contactEmail: p.contactEmail,
);

/// Loads [publisherId], returns its [Publisher] instance, and also checks if
/// [userId] is an admin of the publisher.
///
/// Throws AuthenticationException if the user is provided.
/// Throws AuthorizationException if the user is not an admin for the publisher.
Future<PublisherRow> requirePublisherAdmin(
  String? publisherId,
  String userId,
) async {
  ArgumentError.checkNotNull(userId, 'userId');
  ArgumentError.checkNotNull(publisherId, 'publisherId');
  final p = await publisherBackend.lookupPublisher(publisherId!);
  if (p != null && p.isModerated) {
    throw ModeratedException.publisher(publisherId);
  }
  if (p == null || p.isUnlisted) {
    throw NotFoundException('Publisher $publisherId does not exists.');
  }

  if (!await publisherBackend.isMemberAdmin(p, userId)) {
    _logger.info(
      'Unauthorized access of Publisher($publisherId) from User($userId).',
    );
    throw AuthorizationException.userIsNotAdminForPublisher(publisherId);
  }
  return p;
}

/// Purge [cache] entries for given [publisherId].
Future purgePublisherCache(String publisherId) async {
  await Future.wait([
    cache.publisherPackagesTabContent(publisherId, .listed).purgeAndRepeat(),
    cache.publisherPackagesTabContent(publisherId, .unlisted).purgeAndRepeat(),
    cache.publisherStatus(publisherId).purge(),
    cache.uiPublisherListPageContent().purge(),
  ]);
}

String _publisherWebsite(String domain) => 'https://$domain/';

/// Verify that the [publisherId] parameter looks as acceptable input.
void checkPublisherIdParam(String publisherId) {
  InvalidInputException.checkNotNull(publisherId, 'package');
  InvalidInputException.check(
    publisherId.trim() == publisherId,
    'Invalid publisherId.',
  );
  InvalidInputException.check(
    publisherId.contains('.'),
    'Invalid publisherId.',
  );
  InvalidInputException.checkStringLength(
    publisherId,
    'publisherId',
    minimum: 3,
    maximum: maxPublisherIdLength,
  );
}
