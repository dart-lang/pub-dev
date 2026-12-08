// Copyright (c) 2019, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:gcloud/service_scope.dart' as ss;
import 'package:logging/logging.dart';
import 'package:meta/meta.dart';
// ignore: import_of_legacy_library_into_null_safe
import 'package:neat_cache/neat_cache.dart';
import 'package:pub_dev/admin/backend.dart';
import 'package:pub_dev/admin/models.dart';
import 'package:typed_sql/typed_sql.dart' hide AuthenticationException;

import '../audit/models.dart';
import '../database/database.dart';
import '../database/schema.dart';
import '../frontend/request_context.dart';
import '../service/openid/gcp_openid.dart';
import '../service/openid/github_openid.dart';
import '../shared/configuration.dart';
import '../shared/datastore.dart';
import '../shared/exceptions.dart';
import '../shared/redis_cache.dart' show cache, EntryPurgeExt;
import '../shared/utils.dart';

import 'agent.dart';
import 'auth_provider.dart';
import 'models.dart';

final _logger = Logger('account.backend');

/// The duration or extension of a client session.
const _sessionDuration = Duration(days: 30);

/// Sets the auth provider service.
void registerAuthProvider(AuthProvider authProvider) =>
    ss.register(#_authProvider, authProvider);

/// The active auth provider service.
AuthProvider get authProvider => ss.lookup(#_authProvider) as AuthProvider;

/// Sets the account backend service.
void registerAccountBackend(AccountBackend backend) =>
    ss.register(#_accountBackend, backend);

/// The active account backend service.
AccountBackend get accountBackend =>
    ss.lookup(#_accountBackend) as AccountBackend;

void _registerBearerToken(String token) => ss.register(#_bearerToken, token);
String? _getBearerToken() => ss.lookup(#_bearerToken) as String?;

/// Verifies the current bearer in the request scope and returns the
/// current authenticated user.
///
/// When the token authentication fails, the method throws
/// [AuthenticationException].
///
/// The token may be an oauth2 `access_token` or an openid-connect
/// `id_token` (signed JWT).
///
/// When no associated User entry exists in Datastore, this method will create
/// a new one. When the authenticated email of the user changes, the email
/// field will be updated to the latest one.
Future<AuthenticatedUser> requireAuthenticatedWebUser() async {
  if (requestContext.clientSessionCookieStatus.isPresent) {
    final sessionUser = await accountBackend.tryAuthenticateWebSessionUser(
      sessionId: requestContext.clientSessionCookieStatus.sessionId,
      hasStrictCookie: requestContext.clientSessionCookieStatus.isStrict,
      csrfTokenInHeader: requestContext.csrfToken,
      requiresStrictCookie: true,
    );
    if (sessionUser != null) {
      return sessionUser;
    } else {
      throw AuthenticationException.failed('Session expired.');
    }
  }
  throw AuthenticationException.failed();
}

/// Require that the incoming request is authorized by an administrator with
/// the given [permission].
///
/// Throws [AuthorizationException] if it doesn't have the permission.
Future<SupportAgent> requireAuthenticatedAdmin(
  AdminPermission permission,
) async {
  final agent = await _requireAuthenticatedAgent();
  if (agent is AuthenticatedGcpServiceAccount) {
    final admin = activeConfiguration.admins!.firstWhereOrNull(
      (a) => a.oauthUserId == agent.oauthUserId && a.email == agent.email,
    );
    final isAdmin = admin != null && admin.permissions.contains(permission);
    if (!isAdmin) {
      _logger.warning(
        'Authenticated user (${agent.displayId}) is trying to access unauthorized admin APIs.',
      );
      throw AuthorizationException.userIsNotAdminForPubSite();
    }
    return SupportAgent();
  } else {
    throw AuthenticationException.tokenInvalid('not a GCP service account');
  }
}

/// Verifies the current bearer token in the request scope and returns the
/// current authenticated user or a service agent with the available data.
///
/// For users it verifies that the audience is for the pub client.
Future<AuthenticatedAgent> requireAuthenticatedClient() async {
  final agent = await _requireAuthenticatedAgent();
  if (agent is AuthenticatedUser &&
      agent.audience != activeConfiguration.pubClientAudience) {
    throw AuthenticationException.tokenInvalid(
      'token audience "${agent.audience}" does not match expected value',
    );
  }
  return agent;
}

/// Verifies the current bearer token in the request scope and returns the
/// current authenticated user or a service agent with the available data.
Future<AuthenticatedAgent> _requireAuthenticatedAgent() async {
  final token = _getBearerToken();
  if (token == null || token.isEmpty) {
    throw AuthenticationException.authenticationRequired();
  }

  final authenticatedServiceAgent = await _tryAuthenticateServiceAgent(token);
  if (authenticatedServiceAgent != null) {
    return authenticatedServiceAgent;
  }

  final auth = await authProvider.tryAuthenticateAsUser(token);
  if (auth == null) {
    throw AuthenticationException.failed();
  }

  final user = await accountBackend._lookupOrCreateUserByOauthUserId(auth);
  if (user == null) {
    throw AuthenticationException.failed();
  }
  if (user.isModerated) {
    throw AuthorizationException.blocked();
  }
  if (user.isDeleted) {
    // This may only happen if we have a data inconsistency in the datastore.
    _logger.severe(
      'Login on deleted account: ${user.userId} / ${user.email}',
      AuthorizationException.blocked(),
      StackTrace.current,
    );
    throw AuthorizationException.blocked();
  }
  return AuthenticatedUser(user, audience: auth.audience);
}

Future<AuthenticatedAgent?> _tryAuthenticateServiceAgent(String token) async {
  final idToken = await authProvider.tryAuthenticateAsServiceToken(token);
  if (idToken == null) {
    return null;
  }
  if (idToken.payload.aud.length != 1 ||
      idToken.payload.aud.single !=
          activeConfiguration.externalServiceAudience) {
    throw AssertionError(
      'authProvider.tryAuthenticateAsServiceToken should not return a parsed token with audience mismatch.',
    );
  }

  if (idToken.payload.iss == GitHubJwtPayload.issuerUrl) {
    final payload = GitHubJwtPayload.tryParse(idToken.payload);
    if (payload == null) {
      throw AuthenticationException.tokenInvalid('unable to parse payload');
    }
    return AuthenticatedGitHubAction(idToken: idToken, payload: payload);
  }

  if (idToken.payload.iss == GcpServiceAccountJwtPayload.issuerUrl) {
    final payload = GcpServiceAccountJwtPayload.tryParse(idToken.payload);
    if (payload == null) {
      throw AuthenticationException.tokenInvalid('unable to parse payload');
    }
    return AuthenticatedGcpServiceAccount(idToken: idToken, payload: payload);
  }

  return null;
}

/// Represents the backend for the account handling and authentication.
class AccountBackend {
  final DatastoreDB _db;
  final _emailCache = Cache(
    Cache.inMemoryCacheProvider(1000),
  ).withTTL(Duration(minutes: 10)).withCodec(utf8);

  AccountBackend(this._db);

  /// Returns the user row for the [userId] or null if it does not exists.
  Future<UserRow?> lookupUserById(String userId) async {
    checkUserIdParam(userId);
    return await primaryDatabase.withRetry(
      (db) => db.users.byKey(userId).fetch(),
    );
  }

  /// Returns the list of user rows for the corresponding id in [userIds].
  ///
  /// Returns null in the positions where a user row was missing.
  Future<List<UserRow?>> lookupUsersById(List<String> userIds) async {
    for (final userId in userIds) {
      checkUserIdParam(userId);
    }
    // TODO: rewrite this with an IN-expression (after typed_sql supports it)
    //       or as a chained OR filter condition.
    return await primaryDatabase.withRetry((db) async {
      final result = <UserRow?>[];
      for (final userId in userIds) {
        result.add(await db.users.byKey(userId).fetch());
      }
      return result;
    });
  }

  /// Returns the email address of the [userId].
  ///
  /// Uses in-memory cache to store entries locally for up to 10 minutes.
  Future<String?> getEmailOfUserId(String userId) async {
    checkUserIdParam(userId);
    final entry = _emailCache[userId];
    var email = await entry.get();
    if (email != null) {
      return email;
    }
    final user = await lookupUserById(userId);
    if (user == null) return null;
    email = user.email;
    await entry.set(email);
    return email;
  }

  /// Return the email addresses of the [userIds].
  ///
  /// Returns null in the positions where a [User] entry was missing.
  ///
  /// Uses in-memory cache to store entries locally for up to 10 minutes.
  Future<List<String?>> getEmailsOfUserIds(List<String> userIds) async {
    final result = <String?>[];
    for (final userId in userIds) {
      result.add(await getEmailOfUserId(userId));
    }
    return result;
  }

  /// Returns the list of user rows for the [email] or empty list if it
  /// does not exists.
  Future<List<UserRow>> lookupUsersByEmail(String email) async {
    email = email.toLowerCase();
    return await primaryDatabase.withRetry(
      (db) => db.users.where((u) => u.email.equalsValue(email)).fetch(),
    );
  }

  /// Returns the single user row for the [email].
  @visibleForTesting
  Future<UserRow> lookupUserByEmail(String email) async {
    final users = await lookupUsersByEmail(email);
    return users.single;
  }

  /// Stores the bearer [token] in a new scope.
  ///
  /// The method returns with the response of [fn].
  Future<R> withBearerToken<R>(String? token, Future<R> Function() fn) async {
    if (token == null) {
      return await fn();
    } else {
      return await ss.fork(() async {
            _registerBearerToken(token);
            return await fn();
          })
          as R;
    }
  }

  Future<UserRow?> _lookupUserByOauthUserId(String oauthUserId) async {
    // TODO: This should be cached.
    return await primaryDatabase.withRetry(
      (db) => db.users.byOauthUserId(oauthUserId).fetch(),
    );
  }

  Future<UserRow> _updateUserEmail(UserRow user, String email) async {
    final userId = user.userId;
    await ensureUserInSql(userId);
    await primaryDatabase.transactWithRetry(serializable: true, (db) async {
      final row = await db.users.byKey(userId).fetch();
      if (row == null || row.email == email) return;
      await db.users
          .where((u) => u.userId.equalsValue(userId))
          .update((_, set) => set(email: email.asExpr))
          .execute();
    });
    await mirrorUserToDatastore(userId);
    return (await lookupUserById(userId))!;
  }

  /// Returns a [UserRow] for the authenticated service account.
  /// This method should be used only by admin agents.
  Future<UserRow> userForServiceAccount(
    AuthenticatedGcpServiceAccount authenticatedAgent,
  ) async {
    final user = await _lookupOrCreateUserByOauthUserId(
      AuthResult(
        oauthUserId: authenticatedAgent.oauthUserId,
        email: authenticatedAgent.email,
        audience: authenticatedAgent.audience,
      ),
    );
    if (user == null) {
      throw AuthenticationException.failed();
    }
    return user;
  }

  /// Returns a [UserRow] that matches the [auth] results:
  /// - If there is an entity with the OauthUserID, it will be returned.
  /// - If there is an entity with the email but not OAuthUserID (old account
  ///   that hasn't been used for a while), we will fill the User.oauthUserId
  ///   field and return the entity.
  /// Otherwise (e.g. multiple entities with the same email, or data inconsistency)
  /// the method will return `null`.
  Future<UserRow?> _lookupOrCreateUserByOauthUserId(AuthResult auth) async {
    // Attempt to lookup the user, the common case is that the user exists.
    // If the user exists, it's always cheaper to lookup the user outside a
    // transaction.
    final user = await _lookupUserByOauthUserId(auth.oauthUserId);
    if (user != null && user.email != auth.email && auth.email.isNotEmpty) {
      return await _updateUserEmail(user, auth.email);
    }
    if (user != null) {
      return user;
    }

    final userId = await primaryDatabase.transactWithRetry<String>(
      serializable: true,
      (db) async {
        // Check that the user doesn't exist in this transaction.
        final existing = await db.users.byOauthUserId(auth.oauthUserId).fetch();
        if (existing != null) {
          return existing.userId;
        }

        // Check pre-migrated User with existing email.
        // These are legacy users, we should avoid creation of new users with
        // only emails.
        final usersWithEmail = await db.users
            .where((u) => u.email.equalsValue(auth.email))
            .fetch();
        if (usersWithEmail.length == 1 &&
            usersWithEmail.single.oauthUserId == null &&
            !usersWithEmail.single.isDeleted) {
          // We've found a single pre-migrated, non-deleted User with empty
          // `oauthUserId` field: link it.
          final legacy = usersWithEmail.single;
          final linked = await db.users
              .where(
                (u) =>
                    u.userId.equalsValue(legacy.userId) &
                    u.oauthUserId.isNull() &
                    u.isDeleted.not(),
              )
              .update((_, set) => set(oauthUserId: auth.oauthUserId.asExpr))
              .returnUpdated()
              .executeAndFetch();
          if (linked.isNotEmpty) {
            return legacy.userId;
          }
          // The legacy user was changed concurrently.
          final concurrent = await db.users
              .byOauthUserId(auth.oauthUserId)
              .fetch();
          if (concurrent != null) {
            return concurrent.userId;
          }
        } else if (usersWithEmail.length == 1) {
          _logger.info(
            'Reusing email from User(${usersWithEmail.single.userId}) as user '
            'has a different oauth2 user_id',
          );
        }

        final userId = createUuid();
        await db.users
            .insertValue(
              userId: userId,
              oauthUserId: auth.oauthUserId,
              email: auth.email,
              createdAt: clock.now().toUtc(),
              isDeleted: false,
              isModerated: false,
              moderatedAt: null,
              moderatedReason: null,
            )
            .execute();
        return userId;
      },
    );
    await mirrorUserToDatastore(userId);
    return await lookupUserById(userId);
  }

  /// Updates an existing or creates a new client session for pre-authorization
  /// secrets and post-authorization user information.
  Future<UserSession> createOrUpdateClientSession({String? sessionId}) async {
    final now = clock.now().toUtc();
    final expires = now.add(_sessionDuration);

    // try to update old session first
    if (sessionId != null) {
      final row = await primaryDatabase.transactWithRetry(serializable: true, (
        db,
      ) async {
        final row = await db.userSessions.byKey(sessionId).fetch();
        if (row == null || now.isAfter(row.expires)) {
          return null;
        }
        return await db.userSessions
            .byKey(sessionId)
            .update((_, set) => set(expires: expires.asExpr))
            .returnUpdated()
            .executeAndFetch();
      });
      if (row != null) {
        return row;
      }
    }

    // in the absence of a valid existing session, create a new one
    return await writeUserSessionToSql(
      sessionId: createUuid(),
      created: now,
      expires: expires,
      csrfToken: createUuid(),
      openidNonce: createUuid(),
    );
  }

  /// Updates the [UserSession] with the authenticated profile information.
  /// Returns the new [SessionData] that is also populated in the cache.
  Future<SessionData> updateClientSessionWithProfile({
    required String sessionId,
    required AuthResult profile,
  }) async {
    final now = clock.now().toUtc();
    final expires = now.add(_sessionDuration);
    final info = await authProvider.callTokenInfoWithAccessToken(
      accessToken: profile.accessToken ?? '',
    );
    final user = await _lookupOrCreateUserByOauthUserId(profile);
    if (user == null || user.isModerated || user.isDeleted) {
      throw AuthenticationException.failed();
    }

    final result = await primaryDatabase.transactWithRetry(serializable: true, (
      db,
    ) async {
      final row = await db.userSessions.byKey(sessionId).fetch();
      if (row == null || now.isAfter(row.expires)) {
        throw AuthenticationException.failed('Session has been expired.');
      }
      final oldUserId = row.userId;
      if (oldUserId != null &&
          oldUserId.isNotEmpty &&
          oldUserId != user.userId) {
        // expire old session
        await db.userSessions.byKey(sessionId).delete().execute();

        // create a new session
        final newRow = await db.userSessions
            .insertValue(
              sessionId: createUuid(),
              userId: user.userId,
              email: user.email,
              name: profile.name,
              imageUrl: profile.imageUrl,
              created: now,
              expires: expires,
              authenticatedAt: now,
              csrfToken: createUuid(),
              openidNonce: createUuid(),
              accessToken: profile.accessToken,
              grantedScopes: info.scope,
            )
            .returnInserted()
            .executeAndFetch();
        return (row: newRow, expiredSessionId: sessionId);
      } else {
        // only update the current one
        final updatedRow = await db.userSessions
            .byKey(sessionId)
            .update(
              (_, set) => set(
                userId: user.userId.asExpr,
                email: user.email.asExpr,
                name: profile.name.asExpr,
                imageUrl: profile.imageUrl.asExpr,
                accessToken: profile.accessToken.asExpr,
                grantedScopes: info.scope.asExpr,
                authenticatedAt: now.asExpr,
                expires: expires.asExpr,
              ),
            )
            .returnUpdated()
            .executeAndFetch();
        return (row: updatedRow!, expiredSessionId: null);
      }
    });

    if (result.expiredSessionId != null) {
      await cache.userSessionData(result.expiredSessionId!).purgeAndRepeat();
    }

    final data = SessionData.fromRow(result.row);
    await cache.userSessionData(data.sessionId).set(data);
    return data;
  }

  /// Tries to authenticate the web user with the session cookies and
  /// - if present and if required - the CSRF token.
  Future<AuthenticatedUser?> tryAuthenticateWebSessionUser({
    required String? sessionId,
    required bool hasStrictCookie,
    required String? csrfTokenInHeader,
    required bool requiresStrictCookie,
  }) async {
    if (sessionId == null) {
      return null;
    }
    if (requiresStrictCookie && !hasStrictCookie) {
      return null;
    }

    final session = await getSessionData(sessionId);
    if (session == null || !session.isAuthenticated) {
      return null;
    }

    // assuming that strict mode is always used with CSRF token verification
    if (requiresStrictCookie) {
      if (csrfTokenInHeader == null || csrfTokenInHeader != session.csrfToken) {
        return null;
      }
    }

    final user = await lookupUserById(session.userId!);
    if (user == null || user.isModerated || user.isDeleted) {
      return null;
    }
    return AuthenticatedUser(
      user,
      audience: activeConfiguration.pubServerAudience!,
    );
  }

  /// Returns the user session associated with the [sessionId] or null if it
  /// does not exists.
  ///
  /// First it tries to load the session from cache, then, if it is not in cache,
  /// it will try to load it from the database.
  Future<SessionData?> getSessionData(String sessionId) async {
    final cacheEntry = cache.userSessionData(sessionId);
    final cached = await cacheEntry.get();
    if (cached != null) {
      return cached.isExpired ? null : cached;
    }

    final session = await lookupValidUserSession(sessionId);
    if (session == null) {
      return null;
    }

    final data = SessionData.fromRow(session);
    await cacheEntry.set(data);
    return data;
  }

  /// Returns the [UserSession] associated with the [sessionId] or
  /// `null` if it does not exists.
  ///
  /// Deletes the session entry if it has already expired and
  /// clears the related cache too.
  Future<UserSession?> lookupValidUserSession(String sessionId) async {
    UserSession? session;
    try {
      session = await primaryDatabase.withRetry(
        (db) => db.userSessions.byKey(sessionId).fetch(),
      );
    } catch (e, st) {
      _logger.warning('SQL user session lookup failed: $sessionId', e, st);
      return null;
    }
    if (session == null) {
      return null;
    }
    if (session.isExpired()) {
      await _expireSession(session.sessionId);
      return null;
    }
    return session;
  }

  /// Upserts a session with the given fields into the SQL database.
  Future<UserSession> writeUserSessionToSql({
    required String sessionId,
    String? userId,
    String? email,
    String? name,
    String? imageUrl,
    required DateTime created,
    required DateTime expires,
    DateTime? authenticatedAt,
    String? csrfToken,
    String? openidNonce,
    String? accessToken,
    String? grantedScopes,
  }) async {
    return await primaryDatabase.transactWithRetry(serializable: true, (
      db,
    ) async {
      return await db.userSessions
          .upsertValue(
            sessionId: sessionId,
            userId: userId,
            email: email,
            name: name,
            imageUrl: imageUrl,
            created: created,
            expires: expires,
            authenticatedAt: authenticatedAt,
            csrfToken: csrfToken,
            openidNonce: openidNonce,
            accessToken: accessToken,
            grantedScopes: grantedScopes,
          )
          .returnUpserted()
          .executeAndFetch();
    });
  }

  /// Deletes sessions associated with a [userId] or [sessionId].
  Future<void> deleteUserSessions({String? userId, String? sessionId}) async {
    if (sessionId != null) {
      await _expireSession(sessionId);
    }
    if (userId != null) {
      await _expireSessionsForUserId(userId);
    }
  }

  /// Removes the expired sessions.
  Future<void> deleteExpiredSessions() async {
    final now = clock.now().toUtc();
    // account for possible clock skew
    final ts = now.subtract(Duration(minutes: 15));
    final sessionIds = await primaryDatabase.withRetry(
      (db) => db.userSessions
          .where((s) => s.expires.isBeforeValue(ts))
          .select((s) => (s.sessionId,))
          .fetch(),
    );
    for (final sessionId in sessionIds) {
      await _expireSession(sessionId);
    }
    _logger.info('Deleted ${sessionIds.length} UserSession entries.');
  }

  /// Updates the moderated status of a user.
  ///
  /// Expires all existing user sessions.
  Future<void> updateModeratedFlag(
    String userId,
    bool isModerated, {
    required String? refCaseId,
    required String? moderatedReason,
    required String? note,
  }) async {
    User.checkModeration(
      isModerated: isModerated,
      moderatedReason: moderatedReason,
    );
    if (await ensureUserInSql(userId) == null) {
      throw NotFoundException.resource('User:$userId');
    }
    final user = await primaryDatabase.transactWithRetry(serializable: true, (
      db,
    ) async {
      final row = await db.users.byKey(userId).fetch();
      if (row == null) throw NotFoundException.resource('User:$userId');
      final DateTime? moderatedAt = isModerated ? clock.now().toUtc() : null;
      await db.users
          .where((u) => u.userId.equalsValue(userId))
          .update(
            (_, set) => set(
              isModerated: isModerated.asExpr,
              moderatedAt: moderatedAt.asExpr,
              moderatedReason: moderatedReason.asExpr,
            ),
          )
          .execute();
      return row;
    });
    await mirrorUserToDatastore(userId);
    // The case log is updated after the user: a failure here can be repaired
    // by re-running the action.
    if (refCaseId != null) {
      await adminBackend.appendModerationActionLog(
        refCaseId,
        ModerationSubject.user(user.email!).fqn,
        isModerated ? ModerationAction.apply : ModerationAction.revert,
        note,
      );
    }
    await _expireSessionsForUserId(userId);
    await purgeAccountCache(userId: userId);
  }

  /// Marks the user as deleted, clearing `oauthUserId` and `createdAt`.
  Future<void> markUserDeleted(String userId) async {
    if (await ensureUserInSql(userId) == null) {
      throw NotFoundException.resource('User:$userId');
    }
    final previousOauthUserId = await primaryDatabase.transactWithRetry(
      serializable: true,
      (db) async {
        final row = await db.users.byKey(userId).fetch();
        if (row == null) throw NotFoundException.resource('User:$userId');
        await db.users
            .where((u) => u.userId.equalsValue(userId))
            .update(
              (_, set) => set(
                oauthUserId: (null as String?).asExpr,
                createdAt: (null as DateTime?).asExpr,
                isDeleted: true.asExpr,
              ),
            )
            .execute();
        return row.oauthUserId;
      },
    );
    await mirrorUserToDatastore(
      userId,
      removedOauthUserIds: [?previousOauthUserId],
    );
  }

  /// Removes the [fromUserId] row. The [toUserId] row keeps its `oauthUserId`,
  /// or takes over the removed row's one if it has none, and gets the earlier
  /// `createdAt`.
  Future<void> mergeUserRows(String fromUserId, String toUserId) async {
    final from = await ensureUserInSql(fromUserId);
    InvalidInputException.checkNotNull(from, 'fromUser');
    final to = await ensureUserInSql(toUserId);
    InvalidInputException.checkNotNull(to, 'toUser');
    final removedOauthUserId = await primaryDatabase.transactWithRetry(
      serializable: true,
      (db) async {
        final fromRow = await db.users.byKey(fromUserId).fetch();
        final toRow = await db.users.byKey(toUserId).fetch();
        if (fromRow == null || toRow == null) {
          throw StateError('Users to merge disappeared.');
        }
        final fromCreated = fromRow.createdAt;
        final toCreated = toRow.createdAt;
        final createdAt =
            fromCreated != null &&
                (toCreated == null || toCreated.isAfter(fromCreated))
            ? fromCreated
            : toCreated;
        await db.users.delete(fromUserId).execute();
        final oauthUserId = toRow.oauthUserId ?? fromRow.oauthUserId;
        await db.users
            .where((u) => u.userId.equalsValue(toUserId))
            .update(
              (_, set) => set(
                createdAt: createdAt.asExpr,
                oauthUserId: oauthUserId.asExpr,
              ),
            )
            .execute();
        return oauthUserId == fromRow.oauthUserId ? null : fromRow.oauthUserId;
      },
    );
    await mirrorUserToDatastore(
      fromUserId,
      removedOauthUserIds: [?removedOauthUserId],
    );
    await mirrorUserToDatastore(toUserId);
  }

  /// Returns the SQL row of [userId], copying it from Datastore if missing
  /// from SQL. Returns `null` if neither exists.
  ///
  /// If another SQL row already owns the `oauthUserId` (unique in SQL), the
  /// copy is created without it.
  Future<UserRow?> ensureUserInSql(String userId) async {
    final row = await primaryDatabase.withRetry(
      (db) => db.users.byKey(userId).fetch(),
    );
    if (row != null) return row;
    final user = await _db.lookupOrNull<User>(
      _db.emptyKey.append(User, id: userId),
    );
    if (user == null) return null;
    return await primaryDatabase.transactWithRetry(serializable: true, (
      db,
    ) async {
      final existing = await db.users.byKey(userId).fetch();
      if (existing != null) return existing;
      var oauthUserId = user.oauthUserId;
      if (oauthUserId != null &&
          await db.users.byOauthUserId(oauthUserId).fetch() != null) {
        _logger.warning(
          'The oauthUserId of User(`$userId`) is already used in SQL, '
          'copying it without.',
        );
        oauthUserId = null;
      }
      await db.users
          .insertValue(
            userId: user.userId,
            oauthUserId: oauthUserId,
            email: user.email,
            createdAt: user.created,
            isDeleted: user.isDeleted,
            isModerated: user.isModerated,
            moderatedAt: user.moderatedAt,
            moderatedReason: user.moderatedReason,
          )
          .execute();
      return await db.users.byKey(userId).fetch();
    });
  }

  /// Makes the Datastore [User] and [OAuthUserID] entities of [userId] match
  /// the SQL row (removing them if there is no row).
  ///
  /// [removedOauthUserIds] are previously owned ids whose mappings should be
  /// removed, if they still point to the user.
  ///
  /// If the SQL row changes concurrently, the stale copy is logged and left
  /// to [backfillDatastoreFromSql].
  Future<void> mirrorUserToDatastore(
    String userId, {
    Iterable<String> removedOauthUserIds = const [],
  }) async {
    final row = await primaryDatabase.withRetry(
      (db) => db.users.byKey(userId).fetch(),
    );
    await withRetryTransaction(_db, (tx) async {
      final key = _db.emptyKey.append(User, id: userId);
      final existing = await tx.lookupOrNull<User>(key);
      final inserts = <Model>[];
      final deletes = <Key>[];

      final staleIds = {...removedOauthUserIds, ?existing?.oauthUserId}
        ..remove(row?.oauthUserId);
      for (final id in staleIds) {
        final mappingKey = _db.emptyKey.append(OAuthUserID, id: id);
        final mapping = await tx.lookupOrNull<OAuthUserID>(mappingKey);
        if (mapping != null && mapping.userId == userId) {
          deletes.add(mappingKey);
        }
      }

      if (row == null) {
        if (existing != null) deletes.add(key);
      } else {
        final user =
            existing ??
            (User.init()
              ..parentKey = _db.emptyKey
              ..id = userId);
        user
          ..oauthUserId = row.oauthUserId
          ..email = row.email
          ..created = row.createdAt
          ..isDeleted = row.isDeleted
          ..isModerated = row.isModerated
          ..moderatedAt = row.moderatedAt
          ..moderatedReason = row.moderatedReason;
        inserts.add(user);
        if (row.oauthUserId != null) {
          final mappingKey = _db.emptyKey.append(
            OAuthUserID,
            id: row.oauthUserId,
          );
          final mapping = await tx.lookupOrNull<OAuthUserID>(mappingKey);
          if (mapping == null || mapping.userId != userId) {
            inserts.add(
              OAuthUserID()
                ..parentKey = _db.emptyKey
                ..id = row.oauthUserId
                ..userIdKey = key,
            );
          }
        }
      }
      tx.queueMutations(inserts: inserts, deletes: deletes);
    });
    final current = await primaryDatabase.withRetry(
      (db) => db.users.byKey(userId).fetch(),
    );
    if (!_sameUserRow(row, current)) {
      _logger.warning(
        'The SQL row of user "$userId" changed while mirroring it to Datastore, '
        'the Datastore copy may be stale until the next backfill.',
      );
    }
  }

  bool _sameUserRow(UserRow? a, UserRow? b) {
    if (a == null || b == null) return a == b;
    bool same(DateTime? x, DateTime? y) =>
        x == null || y == null ? x == y : x.isAtSameMomentAs(y);
    return a.oauthUserId == b.oauthUserId &&
        a.email == b.email &&
        same(a.createdAt, b.createdAt) &&
        a.isDeleted == b.isDeleted &&
        a.isModerated == b.isModerated &&
        same(a.moderatedAt, b.moderatedAt) &&
        a.moderatedReason == b.moderatedReason;
  }

  /// Syncs differing or missing Datastore [User] and [OAuthUserID] entities
  /// with SQL, returning the number of changes.
  ///
  /// Datastore entities without a SQL row are left alone (see
  /// [ensureUserInSql]).
  Future<int> backfillDatastoreFromSql() async {
    var count = 0;
    String after = '';
    while (true) {
      final rows = await primaryDatabase.withRetry(
        (db) => db.users
            .where((u) => u.userId.greaterThanValue(after))
            .orderBy((u) => [(u.userId, Order.ascending)])
            .limit(500)
            .fetch(),
      );
      if (rows.isEmpty) break;
      for (final row in rows) {
        if (await _isDatastoreUserInSync(row)) continue;
        await mirrorUserToDatastore(row.userId);
        count++;
      }
      after = rows.last.userId;
    }
    return count;
  }

  Future<bool> _isDatastoreUserInSync(UserRow row) async {
    final user = await _db.lookupOrNull<User>(
      _db.emptyKey.append(User, id: row.userId),
    );
    if (user == null) return false;
    bool same(DateTime? x, DateTime? y) =>
        x == null || y == null ? x == y : x.isAtSameMomentAs(y);
    if (user.oauthUserId != row.oauthUserId ||
        user.email != row.email ||
        !same(user.created, row.createdAt) ||
        user.isDeleted != row.isDeleted ||
        user.isModerated != row.isModerated ||
        !same(user.moderatedAt, row.moderatedAt) ||
        user.moderatedReason != row.moderatedReason) {
      return false;
    }
    if (row.oauthUserId == null) return true;
    final mapping = await _db.lookupOrNull<OAuthUserID>(
      _db.emptyKey.append(OAuthUserID, id: row.oauthUserId),
    );
    return mapping != null && mapping.userId == row.userId;
  }

  /// Retrieves the (created, agent) pairs of all uploader events that
  /// happened between [begin] and [end].
  Future<List<(DateTime created, String agent)>> getUploadEvents({
    DateTime? begin,
    DateTime? end,
  }) {
    return primaryDatabase.withRetry(
      (db) => db.auditLogRecords
          .where((r) {
            var condition = r.kind.equalsValue(
              AuditLogRecordKind.packagePublished,
            );
            if (begin != null) {
              condition = condition & (r.createdAt >= begin.asExpr);
            }
            if (end != null) {
              condition = condition & (r.createdAt < end.asExpr);
            }
            return condition;
          })
          .select((r) => (r.createdAt, r.agent))
          .fetch(),
    );
  }

  /// Scans for all sessions the user has, and invalidates them all.
  Future<void> _expireSessionsForUserId(String userId) async {
    final sessionIds = await primaryDatabase.withRetry(
      (db) => db.userSessions
          .where((session) => session.userId.equalsValue(userId))
          .select((session) => (session.sessionId,))
          .fetch(),
    );
    for (final sessionId in sessionIds) {
      await _expireSession(sessionId);
    }
  }

  /// Removes the session data from the SQL store and cache.
  Future<void> _expireSession(String sessionId) async {
    await primaryDatabase.withRetry(
      (db) => db.userSessions.delete(sessionId).execute(),
    );
    await cache.userSessionData(sessionId).purge();
  }
}

/// Purge [cache] entries for given [userId].
Future<void> purgeAccountCache({required String userId}) async {
  await Future.wait([
    cache.userPackageLikes(userId).purgeAndRepeat(),
    cache.publisherPage(userId).purgeAndRepeat(),
    cache.userUploaderOfPackages(userId).purgeAndRepeat(),
  ]);
}
