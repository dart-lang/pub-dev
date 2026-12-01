// Copyright (c) 2019, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:gcloud/db.dart';
import 'package:pub_dev/account/auth_provider.dart';
import 'package:pub_dev/account/backend.dart';
import 'package:pub_dev/account/models.dart';
import 'package:pub_dev/fake/backend/fake_auth_provider.dart';
import 'package:pub_dev/shared/configuration.dart';
import 'package:pub_dev/shared/exceptions.dart';
import 'package:pub_dev/shared/redis_cache.dart';
import 'package:pub_dev/shared/utils.dart';
import 'package:test/test.dart';

import '../shared/test_models.dart';
import '../shared/test_services.dart';

void main() {
  group('AccountBackend', () {
    testWithProfile(
      'No user',
      fn: () async {
        expect(await accountBackend.getEmailOfUserId(createUuid()), isNull);
      },
    );

    testWithProfile(
      'Invalid userId',
      fn: () async {
        await expectLater(
          accountBackend.getEmailOfUserId('bad-user-id'),
          throwsA(isA<InvalidInputException>()),
        );
      },
    );

    testWithProfile(
      'Successful lookup',
      fn: () async {
        final user = await accountBackend.lookupUserByEmail('user@pub.dev');
        final email = await accountBackend.getEmailOfUserId(user.userId);
        expect(email, 'user@pub.dev');
        final u = await accountBackend.lookupUserById(user.userId);
        expect(u!.email, 'user@pub.dev');
        expect(u.oauthUserId, isNotNull);
        expect(u.userId, user.userId);
      },
    );

    testWithProfile(
      'Create missing user',
      fn: () async {
        final oldIds = await dbService
            .query<User>()
            .run()
            .map((u) => u.userId)
            .toList();

        final u = await withFakeAuthRequestContext(
          'new-user@pub.dev',
          () => requireAuthenticatedWebUser(),
        );
        expect(u.userId, hasLength(36));
        expect(u.oauthUserId, isNotNull);
        expect(u.email, 'new-user@pub.dev');

        final ids = await dbService
            .query<User>()
            .run()
            .map((u) => u.userId)
            .toList();
        expect(ids.length, oldIds.length + 1);
        expect(ids.contains(u.userId), isTrue);
      },
    );

    testWithProfile(
      'Authenticate: token failure',
      fn: () async {
        await expectLater(
          () => accountBackend.withBearerToken(
            '',
            () => requireAuthenticatedWebUser(),
          ),
          throwsA(isA<AuthenticationException>()),
        );
      },
    );

    testWithProfile(
      'Authenticate: pre-created',
      fn: () async {
        final ids1 = await dbService
            .query<OAuthUserID>()
            .run()
            .map((u) => u.oauthUserId)
            .toSet();
        expect(ids1, {'admin-pub-dev', 'user-pub-dev'});

        String? userId;
        await withFakeAuthRequestContext('a@example.com', () async {
          final u1 = await requireAuthenticatedWebUser();
          expect(u1.userId, hasLength(36));
          expect(u1.email, 'a@example.com');
          userId = u1.userId;
        });

        final u2 = await accountBackend.lookupUserById(userId!);
        expect(u2!.email, 'a@example.com');
        expect(u2.oauthUserId, 'a-example-com');

        final ids2 = await dbService
            .query<OAuthUserID>()
            .run()
            .map((u) => u.oauthUserId)
            .toSet();
        expect(ids2, {'admin-pub-dev', 'user-pub-dev', 'a-example-com'});
      },
    );

    testWithProfile(
      'Authenticate: new user',
      fn: () async {
        final ids1 = await dbService
            .query<OAuthUserID>()
            .run()
            .map((u) => u.oauthUserId)
            .toSet();
        expect(ids1, {'admin-pub-dev', 'user-pub-dev'});

        await withFakeAuthRequestContext('c@example.com', () async {
          final u1 = await requireAuthenticatedWebUser();
          expect(u1.userId, hasLength(36));
          expect(u1.email, 'c@example.com');

          final u2 = await accountBackend.lookupUserById(u1.userId);
          expect(u2!.email, 'c@example.com');
          expect(u2.oauthUserId, 'c-example-com');
        });

        final ids2 = await dbService
            .query<OAuthUserID>()
            .run()
            .map((u) => u.oauthUserId)
            .toSet();
        expect(ids2, {'admin-pub-dev', 'c-example-com', 'user-pub-dev'});
      },
    );

    group('session web user', () {
      testWithProfile(
        'no headers',
        testProfile: emptyTestProfile,
        fn: () async {
          expect(
            await accountBackend.tryAuthenticateWebSessionUser(
              sessionId: null,
              hasStrictCookie: true,
              csrfTokenInHeader: null,
              requiresStrictCookie: false,
            ),
            null,
          );
        },
      );

      testWithProfile(
        'UserSession entry not present',
        testProfile: emptyTestProfile,
        fn: () async {
          expect(
            await accountBackend.tryAuthenticateWebSessionUser(
              sessionId: 'session-id',
              hasStrictCookie: true,
              csrfTokenInHeader: null,
              requiresStrictCookie: false,
            ),
            null,
          );
        },
      );

      testWithProfile(
        'session not authenticated',
        testProfile: emptyTestProfile,
        fn: () async {
          final session = await accountBackend.createOrUpdateClientSession();
          expect(
            await accountBackend.tryAuthenticateWebSessionUser(
              sessionId: session.sessionId,
              hasStrictCookie: true,
              csrfTokenInHeader: null,
              requiresStrictCookie: false,
            ),
            null,
          );
        },
      );

      testWithProfile(
        'no csrf token or bad csrf token',
        testProfile: emptyTestProfile,
        fn: () async {
          final email = 'user@pub.dev';
          final oauthUserId = fakeOauthUserIdFromEmail(email);
          final session = await accountBackend.createOrUpdateClientSession();
          await accountBackend.updateClientSessionWithProfile(
            sessionId: session.sessionId,
            profile: AuthResult(
              oauthUserId: oauthUserId,
              email: email,
              audience: activeConfiguration.pubServerAudience!,
              accessToken: createFakeServiceAccountToken(
                email: email,
                audience: activeConfiguration.pubServerAudience,
              ),
            ),
          );
          expect(
            await accountBackend.tryAuthenticateWebSessionUser(
              sessionId: session.sessionId,
              hasStrictCookie: true,
              csrfTokenInHeader: null,
              requiresStrictCookie: true,
            ),
            null,
          );
          expect(
            await accountBackend.tryAuthenticateWebSessionUser(
              sessionId: session.sessionId,
              hasStrictCookie: true,
              csrfTokenInHeader: 'bad-token',
              requiresStrictCookie: true,
            ),
            null,
          );
        },
      );

      testWithProfile(
        'success',
        testProfile: emptyTestProfile,
        fn: () async {
          final email = 'user@pub.dev';
          final oauthUserId = fakeOauthUserIdFromEmail(email);
          final session = await accountBackend.createOrUpdateClientSession();
          await accountBackend.updateClientSessionWithProfile(
            sessionId: session.sessionId,
            profile: AuthResult(
              oauthUserId: oauthUserId,
              email: email,
              audience: activeConfiguration.pubServerAudience!,
              accessToken: createFakeServiceAccountToken(
                email: email,
                audience: activeConfiguration.pubServerAudience,
              ),
            ),
          );
          final authenticatedUser = await accountBackend
              .tryAuthenticateWebSessionUser(
                sessionId: session.sessionId,
                hasStrictCookie: true,
                csrfTokenInHeader: session.csrfToken,
                requiresStrictCookie: true,
              );
          expect(authenticatedUser?.email, email);

          // repeated call keeps session
          final sessionData = await accountBackend
              .updateClientSessionWithProfile(
                sessionId: session.sessionId,
                profile: AuthResult(
                  oauthUserId: oauthUserId,
                  email: email,
                  audience: activeConfiguration.pubServerAudience!,
                  accessToken: createFakeServiceAccountToken(
                    email: email,
                    audience: activeConfiguration.pubServerAudience,
                  ),
                ),
              );
          expect(sessionData.sessionId, session.sessionId);
        },
      );

      testWithProfile(
        'success - user change',
        testProfile: emptyTestProfile,
        fn: () async {
          final email = 'user@pub.dev';
          final oauthUserId = fakeOauthUserIdFromEmail(email);
          final session = await accountBackend.createOrUpdateClientSession();
          await accountBackend.updateClientSessionWithProfile(
            sessionId: session.sessionId,
            profile: AuthResult(
              oauthUserId: oauthUserId,
              email: email,
              audience: activeConfiguration.pubServerAudience!,
              accessToken: createFakeServiceAccountToken(
                email: email,
                audience: activeConfiguration.pubServerAudience,
              ),
            ),
          );
          final authenticatedUser = await accountBackend
              .tryAuthenticateWebSessionUser(
                sessionId: session.sessionId,
                hasStrictCookie: true,
                csrfTokenInHeader: session.csrfToken,
                requiresStrictCookie: true,
              );
          expect(authenticatedUser?.email, email);

          // repeated call changes session
          final newEmail = 'admin@pub.dev';
          final sessionData = await accountBackend
              .updateClientSessionWithProfile(
                sessionId: session.sessionId,
                profile: AuthResult(
                  oauthUserId: fakeOauthUserIdFromEmail(newEmail),
                  email: newEmail,
                  audience: activeConfiguration.pubServerAudience!,
                  accessToken: createFakeServiceAccountToken(
                    email: email,
                    audience: activeConfiguration.pubServerAudience,
                  ),
                ),
              );
          expect(sessionData.sessionId, isNot(session.sessionId));
          expect(await cache.userSessionData(session.sessionId).get(), isNull);
        },
      );

      testWithProfile(
        'success - new email for known oauthUserId',
        testProfile: emptyTestProfile,
        fn: () async {
          final email1 = 'user@pub.dev';
          final oauthUserId1 = fakeOauthUserIdFromEmail(email1);
          final session1 = await accountBackend.createOrUpdateClientSession();
          await accountBackend.updateClientSessionWithProfile(
            sessionId: session1.sessionId,
            profile: AuthResult(
              oauthUserId: oauthUserId1,
              email: email1,
              audience: activeConfiguration.pubServerAudience!,
              accessToken: createFakeServiceAccountToken(
                email: email1,
                audience: activeConfiguration.pubServerAudience,
              ),
            ),
          );
          final authenticatedUser1 = await accountBackend
              .tryAuthenticateWebSessionUser(
                sessionId: session1.sessionId,
                hasStrictCookie: true,
                csrfTokenInHeader: session1.csrfToken,
                requiresStrictCookie: true,
              );
          expect(authenticatedUser1!.email, email1);
          final userId1 = authenticatedUser1.userId;
          expect(userId1, hasLength(36));

          final oauthIdsBefore = await dbService
              .query<OAuthUserID>()
              .run()
              .map((u) => u.oauthUserId)
              .toSet();
          expect(oauthIdsBefore, contains(oauthUserId1));

          // change the email but keep the oauthUserId
          final newEmail = 'renamed@pub.dev';
          final session2 = await accountBackend.updateClientSessionWithProfile(
            sessionId: session1.sessionId,
            profile: AuthResult(
              oauthUserId: oauthUserId1,
              email: newEmail,
              audience: activeConfiguration.pubServerAudience!,
              accessToken: createFakeServiceAccountToken(
                email: newEmail,
                audience: activeConfiguration.pubServerAudience,
              ),
            ),
          );

          // resolves to the same user and session
          expect(session2.sessionId, session1.sessionId);
          expect(session2.userId, userId1);
          expect(session2.email, newEmail);

          // User entity's email is updated in place
          final u = await accountBackend.lookupUserById(userId1);
          expect(u!.userId, userId1);
          expect(u.email, newEmail);
          expect(u.oauthUserId, oauthUserId1);

          // new email resolves to the same user
          final byNewEmail = await accountBackend.lookupUserByEmail(newEmail);
          expect(byNewEmail.userId, userId1);

          // the old one no longer resolves
          expect(await accountBackend.lookupUsersByEmail(email1), isEmpty);

          // no new OAuthUserID mapping is created
          final oauthIdsAfter = await dbService
              .query<OAuthUserID>()
              .run()
              .map((u) => u.oauthUserId)
              .toSet();
          expect(oauthIdsAfter, oauthIdsBefore);

          // re-authenticated session is also updated
          final reauthenticated = await accountBackend
              .tryAuthenticateWebSessionUser(
                sessionId: session1.sessionId,
                hasStrictCookie: true,
                csrfTokenInHeader: session1.csrfToken,
                requiresStrictCookie: true,
              );
          expect(reauthenticated?.userId, userId1);
          expect(reauthenticated?.email, newEmail);
        },
      );

      testWithProfile(
        'success - prefers verified access token email over legacy id_token email',
        testProfile: emptyTestProfile,
        fn: () async {
          final oldEmail = 'old@gmail.com';
          final oauthUserId = fakeOauthUserIdFromEmail(oldEmail);
          final session1 = await accountBackend.createOrUpdateClientSession();
          await accountBackend.updateClientSessionWithProfile(
            sessionId: session1.sessionId,
            profile: AuthResult(
              oauthUserId: oauthUserId,
              email: oldEmail,
              audience: activeConfiguration.pubServerAudience!,
              accessToken: createFakeServiceAccountToken(
                email: oldEmail,
                audience: activeConfiguration.pubServerAudience,
                oauthUserId: oauthUserId,
              ),
            ),
          );
          final userId = (await accountBackend.lookupUserByEmail(
            oldEmail,
          )).userId;

          // Warm in-memory _emailCache and create a second active session
          // cached in Redis to verify both caches stay in sync.
          expect(await accountBackend.getEmailOfUserId(userId), oldEmail);
          final sessionOther = await accountBackend
              .createOrUpdateClientSession();
          await accountBackend.updateClientSessionWithProfile(
            sessionId: sessionOther.sessionId,
            profile: AuthResult(
              oauthUserId: oauthUserId,
              email: oldEmail,
              audience: activeConfiguration.pubServerAudience!,
              accessToken: createFakeServiceAccountToken(
                email: oldEmail,
                audience: activeConfiguration.pubServerAudience,
                oauthUserId: oauthUserId,
              ),
            ),
          );
          expect(
            (await accountBackend.getSessionData(
              sessionOther.sessionId,
            ))?.email,
            oldEmail,
          );

          // Simulate Google returning the old email in id_token while
          // tokeninfo?access_token returns the updated primary email.
          final session2 = await accountBackend.updateClientSessionWithProfile(
            sessionId: session1.sessionId,
            profile: AuthResult(
              oauthUserId: oauthUserId,
              email: oldEmail,
              audience: activeConfiguration.pubServerAudience!,
              accessToken: createFakeServiceAccountToken(
                email: 'New@Gmail.com',
                audience: activeConfiguration.pubServerAudience,
                oauthUserId: oauthUserId,
                emailVerified: true,
              ),
            ),
          );

          expect(session2.sessionId, session1.sessionId);
          expect(session2.userId, userId);
          expect(session2.email, 'new@gmail.com');

          // User row and _emailCache are updated; other active sessions are expired.
          final user = await accountBackend.lookupUserById(userId);
          expect(user!.email, 'new@gmail.com');
          expect(
            await accountBackend.getEmailOfUserId(userId),
            'new@gmail.com',
          );
          expect(await accountBackend.lookupUsersByEmail(oldEmail), isEmpty);
          expect(
            (await accountBackend.lookupUserByEmail('new@gmail.com')).userId,
            userId,
          );
          expect(
            await accountBackend.getSessionData(sessionOther.sessionId),
            isNull,
          );

          // An email change observed via bearer-token auth expires all web sessions.
          await accountBackend.withBearerToken(
            createFakeServiceAccountToken(
              email: 'cli-renamed@gmail.com',
              audience: activeConfiguration.pubClientAudience,
              oauthUserId: oauthUserId,
            ),
            () async {
              final agent = await requireAuthenticatedClient();
              expect(agent.displayId, 'cli-renamed@gmail.com');
            },
          );
          expect(
            await accountBackend.getSessionData(session2.sessionId),
            isNull,
          );
        },
      );

      testWithProfile(
        'ignores unverified or mismatched access token info email',
        testProfile: emptyTestProfile,
        fn: () async {
          final email = 'old@gmail.com';
          final oauthUserId = fakeOauthUserIdFromEmail(email);
          final session = await accountBackend.createOrUpdateClientSession();
          await accountBackend.updateClientSessionWithProfile(
            sessionId: session.sessionId,
            profile: AuthResult(
              oauthUserId: oauthUserId,
              email: email,
              audience: activeConfiguration.pubServerAudience!,
              accessToken: createFakeServiceAccountToken(
                email: email,
                audience: activeConfiguration.pubServerAudience,
                oauthUserId: oauthUserId,
              ),
            ),
          );

          // Unverified email in tokeninfo must be ignored.
          final unverified = await accountBackend
              .updateClientSessionWithProfile(
                sessionId: session.sessionId,
                profile: AuthResult(
                  oauthUserId: oauthUserId,
                  email: email,
                  audience: activeConfiguration.pubServerAudience!,
                  accessToken: createFakeServiceAccountToken(
                    email: 'unverified@gmail.com',
                    audience: activeConfiguration.pubServerAudience,
                    oauthUserId: oauthUserId,
                    emailVerified: false,
                  ),
                ),
              );
          expect(unverified.email, email);

          // Different oauthUserId in tokeninfo must be ignored.
          final wrongUser = await accountBackend.updateClientSessionWithProfile(
            sessionId: session.sessionId,
            profile: AuthResult(
              oauthUserId: oauthUserId,
              email: email,
              audience: activeConfiguration.pubServerAudience!,
              accessToken: createFakeServiceAccountToken(
                email: 'other@gmail.com',
                audience: activeConfiguration.pubServerAudience,
                oauthUserId: 'different-oauth-user-id',
                emailVerified: true,
              ),
            ),
          );
          expect(wrongUser.email, email);

          // Different audience in tokeninfo must be ignored.
          final wrongAudience = await accountBackend
              .updateClientSessionWithProfile(
                sessionId: session.sessionId,
                profile: AuthResult(
                  oauthUserId: oauthUserId,
                  email: email,
                  audience: activeConfiguration.pubServerAudience!,
                  accessToken: createFakeServiceAccountToken(
                    email: 'wrong-aud@gmail.com',
                    audience: 'other-audience',
                    oauthUserId: oauthUserId,
                    emailVerified: true,
                  ),
                ),
              );
          expect(wrongAudience.email, email);
        },
      );

      testWithProfile(
        'normalizes mixed-case email from JWT authentication',
        testProfile: emptyTestProfile,
        fn: () async {
          final auth = await authProvider.tryAuthenticateAsUser(
            createFakeServiceAccountToken(
              email: 'MixedCase@Pub.Dev',
              audience: activeConfiguration.pubServerAudience,
            ),
          );
          expect(auth, isNotNull);
          expect(auth!.email, 'mixedcase@pub.dev');
        },
      );
    });
  });
}
