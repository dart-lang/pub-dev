// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:_pub_shared/data/package_api.dart' as api;
import 'package:_pub_shared/utils/sdk_version_cache.dart';
import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:gcloud/service_scope.dart' as ss;
import 'package:logging/logging.dart';
import 'package:pub_semver/pub_semver.dart';
import 'package:typed_sql/typed_sql.dart' hide AuthenticationException;

import '../account/agent.dart';
import '../account/backend.dart';
import '../audit/backend.dart';
import '../audit/models.dart';
import '../database/database.dart';
import '../database/schema.dart';
import '../scorecard/backend.dart';
import '../service/download_counts/backend.dart';
import '../service/email/backend.dart';
import '../service/email/email_sender.dart';
import '../service/email/email_templates.dart';
import '../shared/exceptions.dart';
import '../shared/urls.dart' as urls;
import '../shared/utils.dart' show canonicalizeVersion, createUuid;
import '../shared/versions.dart';
import 'backend.dart';

final _logger = Logger('pub.package.deletion_request');

/// Retention period for [PackageDeletionRequest] rows, matching the default
/// audit log retention window.
const packageDeletionRequestTtl = Duration(days: 61);

/// Standard policy window for accidental-publication unpublishing requests.
const packageDeletionPolicyWindow = Duration(hours: 48);

/// Maximum number of recent visible versions rendered as checkboxes on the
/// package admin page.
const maxListedDeletionVersions = 20;

/// Maximum number of versions allowed in a single version-scoped deletion
/// request.
const maxVersionsPerDeletionRequest = 50;

/// Minimum trimmed length of the mandatory deletion-request reason.
const minDeletionReasonLength = 20;

/// Maximum trimmed length of the mandatory deletion-request reason.
const maxDeletionReasonLength = 4096;

/// Lifecycle status values for [PackageDeletionRequest].
abstract final class PackageDeletionRequestStatus {
  /// Awaiting review by `support@pub.dev`.
  static const pending = 'pending';

  /// Approved and applied by a site administrator.
  static const fulfilled = 'fulfilled';

  /// Declined by a site administrator.
  static const rejected = 'rejected';

  /// Cancelled by a package administrator before fulfillment.
  static const withdrawn = 'withdrawn';

  /// All supported status values.
  static const values = <String>[pending, fulfilled, rejected, withdrawn];
}

/// Summary of a visible package version shown in the admin-page deletion form.
final class PackageDeletionVersionOption {
  /// Canonical version string.
  final String version;

  /// When the version was published (UTC).
  final DateTime createdAt;

  /// Whether the version is marked retracted.
  final bool isRetracted;

  PackageDeletionVersionOption({
    required this.version,
    required this.createdAt,
    required this.isRetracted,
  });
}

/// Pending deletion request paired with the requester's display email for
/// rendering on the package admin page.
final class PendingPackageDeletionRequestView {
  /// The pending request row.
  final PackageDeletionRequest request;

  /// The requester's email address, or `null` if unavailable.
  final String? requestedByEmail;

  PendingPackageDeletionRequestView({
    required this.request,
    required this.requestedByEmail,
  });
}

/// Sets the active [PackageDeletionRequestBackend].
void registerPackageDeletionRequestBackend(
  PackageDeletionRequestBackend backend,
) => ss.register(#_packageDeletionRequestBackend, backend);

/// The active [PackageDeletionRequestBackend].
PackageDeletionRequestBackend get packageDeletionRequestBackend =>
    ss.lookup(#_packageDeletionRequestBackend) as PackageDeletionRequestBackend;

/// Whether [publishedAt] falls within [packageDeletionPolicyWindow] of
/// [referenceTime].
bool isWithinDeletionPolicyWindow(
  DateTime publishedAt,
  DateTime referenceTime,
) => referenceTime.difference(publishedAt) <= packageDeletionPolicyWindow;

/// Backend for authenticated package and package-version deletion requests.
final class PackageDeletionRequestBackend {
  /// Submits a deletion request for [packageName] on behalf of the
  /// authenticated web-session package administrator.
  ///
  /// Throws [AuthenticationException] or [AuthorizationException] if the caller
  /// is not an authenticated package administrator, [InvalidInputException] if
  /// [body] is invalid, [NotFoundException] if [packageName] does not exist,
  /// [ConflictException] if a pending request already exists,
  /// [RateLimitException] if rate limits are exceeded, and
  /// [EmailSenderException] if the email to `support@pub.dev` cannot be sent.
  Future<api.PackageDeletionRequestInfo> createRequest(
    String packageName,
    api.CreatePackageDeletionRequest body,
  ) async {
    checkPackageVersionParams(packageName);
    final authenticatedUser = await requireAuthenticatedWebUser();
    final user = authenticatedUser.user;
    final userEmail = user.email;
    InvalidInputException.check(
      userEmail != null && isValidEmail(userEmail),
      'Authenticated user does not have a valid email address.',
    );

    InvalidInputException.checkAnyOf(
      body.scope,
      'scope',
      api.PackageDeletionScope.values,
    );
    InvalidInputException.checkAnyOf(
      body.reasonCategory,
      'reasonCategory',
      api.PackageDeletionReasonCategory.values,
    );
    final reason = body.reason.trim();
    InvalidInputException.checkStringLength(
      reason,
      'reason',
      minimum: minDeletionReasonLength,
      maximum: maxDeletionReasonLength,
    );
    InvalidInputException.check(
      body.acknowledgePermanentBlock,
      'You must acknowledge that deleted package names and version numbers cannot be reused.',
    );

    List<String>? canonicalRequestedVersions;
    if (body.scope == api.PackageDeletionScope.package) {
      InvalidInputException.check(
        body.versions == null || body.versions!.isEmpty,
        '"versions" must be empty when "scope" is "package".',
      );
    } else {
      final rawVersions = body.versions;
      InvalidInputException.check(
        rawVersions != null && rawVersions.isNotEmpty,
        'Select at least one version to delete.',
      );
      InvalidInputException.check(
        rawVersions!.length <= maxVersionsPerDeletionRequest,
        'At most $maxVersionsPerDeletionRequest versions can be requested at once.',
      );
      final seen = <String>{};
      for (final raw in rawVersions) {
        final trimmed = raw.trim();
        final canonical = canonicalizeVersion(trimmed);
        if (canonical == null) {
          throw InvalidInputException.canonicalizeVersionError(trimmed);
        }
        if (!seen.add(canonical)) {
          throw InvalidInputException('Duplicate version "$canonical".');
        }
      }
      canonicalRequestedVersions = seen.toList()..sort(_compareVersions);
    }

    final created = await primaryDatabase.transactWithRetry(serializable: true, (
      db,
    ) async {
      final pkg = await db.packages.byKey(packageName).fetch();
      if (pkg == null) {
        throw NotFoundException.resource('package "$packageName"');
      }
      if (!await packageBackend.isPackageRowAdmin(pkg, user.userId, db: db)) {
        throw AuthorizationException.userIsNotAdminForPackage(packageName);
      }

      final now = clock.now().toUtc();
      final existing = await db.packageDeletionRequests
          .where(
            (r) =>
                r.package.equalsValue(packageName) &
                r.status.equalsValue(PackageDeletionRequestStatus.pending) &
                (r.expiresAt > now.asExpr),
          )
          .limit(1)
          .fetch();
      if (existing.isNotEmpty) {
        throw ConflictException.deletionRequestAlreadyPending(packageName);
      }

      final visibleRows = await db.packageVersions
          .where(
            (v) =>
                v.package.equalsValue(packageName) &
                v.isModerated.not() &
                v.isAdminDeleted.not(),
          )
          .select((v) => (v.version, v.createdAt, v.isRetracted))
          .fetch();
      final visibleByVersion = {
        for (final (version, createdAt, isRetracted) in visibleRows)
          version: (createdAt: createdAt, isRetracted: isRetracted),
      };
      final snapshotVersions = visibleByVersion.keys.toList()
        ..sort(_compareVersions);

      if (canonicalRequestedVersions != null) {
        for (final v in canonicalRequestedVersions) {
          if (!visibleByVersion.containsKey(v)) {
            throw InvalidInputException(
              'Version "$v" does not exist or is not visible for package "$packageName".',
            );
          }
        }
        if (canonicalRequestedVersions.length >= visibleByVersion.length) {
          throw InvalidInputException(
            'Cannot request deletion of all visible versions. '
            'Request deletion of the entire package instead.',
          );
        }
      }

      final requestId = createUuid();
      final expiresAt = now.add(packageDeletionRequestTtl);
      final auditEntry = await AuditLogEntry.packageDeletionRequested(
        userId: user.userId,
        userEmail: userEmail,
        package: packageName,
        publisherId: pkg.publisherId,
        requestId: requestId,
        versions: canonicalRequestedVersions,
        reasonCategory: body.reasonCategory,
      );

      await db.packageDeletionRequests
          .insertValue(
            id: requestId,
            package: packageName,
            requestedByUserId: user.userId,
            versionsJson: canonicalRequestedVersions == null
                ? null
                : JsonValue(canonicalRequestedVersions),
            snapshotVersionsJson: JsonValue(snapshotVersions),
            reasonCategory: body.reasonCategory,
            status: PackageDeletionRequestStatus.pending,
            createdAt: now,
            resolvedAt: null,
            resolvedBy: null,
            expiresAt: expiresAt,
          )
          .execute();
      await auditBackend.upsertIntoSql(db, auditEntry);

      final row = (await db.packageDeletionRequests.byKey(requestId).fetch())!;
      return (
        request: row,
        package: pkg,
        visibleByVersion: visibleByVersion,
        auditRecordId: auditEntry.id!,
      );
    });

    final req = created.request;
    final pkg = created.package;
    final categoryLabel =
        api.PackageDeletionReasonCategory.labels[req.reasonCategory] ??
        req.reasonCategory;
    late final List<String> otherAdminEmails;
    try {
      final allAdminEmails = await packageBackend
          .listAdminNotificationEmailsForPackage(pkg.name, pkg.publisherId);
      otherAdminEmails =
          allAdminEmails
              .where((e) => e.toLowerCase() != userEmail!.toLowerCase())
              .toSet()
              .toList()
            ..sort();

      final downloads30Days = downloadCountsBackend.lookup30DaysTotalCounts(
        pkg.name,
      );
      final supportBody = _buildSupportEmailBody(
        request: req,
        package: pkg,
        requesterEmail: userEmail!,
        categoryLabel: categoryLabel,
        reason: reason,
        visibleByVersion: created.visibleByVersion,
        otherAdminsCount: otherAdminEmails.length,
        downloads30Days: downloads30Days,
      );

      await emailSender.sendMessage(
        createPackageDeletionRequestSupportEmail(
          requestId: req.id,
          packageName: pkg.name,
          requesterEmail: userEmail,
          bodyText: supportBody,
        ),
      );
    } catch (e, st) {
      _logger.warning(
        'Failed to send deletion request email for ${req.id} (${pkg.name}); '
        'removing pending request.',
        e,
        st,
      );
      await _rollbackUnsentRequest(req.id, created.auditRecordId);
      rethrow;
    }

    if (otherAdminEmails.isNotEmpty) {
      try {
        final notice = createPackageDeletionRequestAdminNoticeEmail(
          requestId: req.id,
          packageName: pkg.name,
          versions: req.versions,
          requesterEmail: userEmail,
          reasonCategoryLabel: categoryLabel,
          otherAdmins: otherAdminEmails.map(EmailAddress.new).toList(),
        );
        final emailId = await primaryDatabase.transactWithRetry(
          (db) => emailBackend.enqueue(db, notice),
        );
        await emailBackend.trySendOutgoingEmail(emailId);
      } catch (e, st) {
        _logger.warning(
          'Failed to enqueue/send co-admin notice for deletion request '
          '${req.id} (${pkg.name}).',
          e,
          st,
        );
      }
    }

    return _toApiInfo(req);
  }

  /// Withdraws a pending deletion request [requestId] for [packageName] on
  /// behalf of any authenticated package administrator.
  ///
  /// Throws [AuthenticationException] or [AuthorizationException] if the caller
  /// is not an authenticated package administrator, [NotFoundException] if the
  /// package or request does not exist, and [ConflictException] if the request
  /// is no longer pending or has expired.
  Future<api.PackageDeletionRequestInfo> withdrawRequest(
    String packageName,
    String requestId,
  ) async {
    checkPackageVersionParams(packageName);
    InvalidInputException.check(
      requestId.isNotEmpty && requestId.length <= 64,
      'Invalid "requestId".',
    );
    final authenticatedUser = await requireAuthenticatedWebUser();
    final user = authenticatedUser.user;

    final updated = await primaryDatabase.transactWithRetry(
      serializable: true,
      (db) async {
        final pkg = await db.packages.byKey(packageName).fetch();
        if (pkg == null) {
          throw NotFoundException.resource('package "$packageName"');
        }
        if (!await packageBackend.isPackageRowAdmin(pkg, user.userId, db: db)) {
          throw AuthorizationException.userIsNotAdminForPackage(packageName);
        }

        final req = await db.packageDeletionRequests.byKey(requestId).fetch();
        if (req == null || req.package != packageName) {
          throw NotFoundException.resource('deletion request "$requestId"');
        }
        if (req.status != PackageDeletionRequestStatus.pending) {
          throw ConflictException.deletionRequestConflict(
            'Deletion request "$requestId" is not pending '
            '(status: ${req.status}).',
          );
        }
        final now = clock.now().toUtc();
        if (req.isExpiredAt(now)) {
          throw ConflictException.deletionRequestConflict(
            'Deletion request "$requestId" has expired.',
          );
        }

        await db.packageDeletionRequests
            .byKey(requestId)
            .update(
              (_, set) => set(
                status: PackageDeletionRequestStatus.withdrawn.asExpr,
                resolvedAt: now.asExpr,
                resolvedBy: user.userId.asExpr,
              ),
            )
            .execute();

        await auditBackend.upsertIntoSql(
          db,
          await AuditLogEntry.packageDeletionRequestWithdrawn(
            userId: user.userId,
            userEmail: user.email,
            requestedByUserId: req.requestedByUserId,
            package: packageName,
            publisherId: pkg.publisherId,
            requestId: requestId,
            versions: req.versions,
          ),
        );

        return (await db.packageDeletionRequests.byKey(requestId).fetch())!;
      },
    );

    final userEmail = user.email;
    if (userEmail != null && isValidEmail(userEmail)) {
      try {
        await emailSender.sendMessage(
          createPackageDeletionRequestWithdrawnEmail(
            messageId: createUuid(),
            requestId: updated.id,
            packageName: updated.package,
            versions: updated.versions,
            withdrawnByEmail: userEmail,
          ),
        );
      } catch (e, st) {
        _logger.warning(
          'Failed to send withdrawal email for deletion request '
          '${updated.id} (${updated.package}).',
          e,
          st,
        );
      }
    }

    return _toApiInfo(updated);
  }

  /// Looks up the active (non-expired) pending deletion request for
  /// [packageName], or `null` if none exists.
  Future<PendingPackageDeletionRequestView?> lookupPendingRequestView(
    String packageName,
  ) async {
    final now = clock.now().toUtc();
    final rows = await primaryDatabase.withRetry(
      (db) => db.packageDeletionRequests
          .where(
            (r) =>
                r.package.equalsValue(packageName) &
                r.status.equalsValue(PackageDeletionRequestStatus.pending) &
                (r.expiresAt > now.asExpr),
          )
          .orderBy((r) => [(r.createdAt, Order.descending)])
          .limit(1)
          .fetch(),
    );
    if (rows.isEmpty) return null;
    final req = rows.single;
    final requester = await accountBackend.lookupUserById(
      req.requestedByUserId,
    );
    return PendingPackageDeletionRequestView(
      request: req,
      requestedByEmail: requester == null || requester.isDeleted
          ? null
          : requester.email,
    );
  }

  /// Loads up to [maxListedDeletionVersions] most recently published visible
  /// versions of [packageName], along with the total count of visible versions.
  Future<
    ({List<PackageDeletionVersionOption> recentVersions, int totalVisibleCount})
  >
  loadAdminPageVersions(String packageName) async {
    return await primaryDatabase.withRetry((db) async {
      final visible = db.packageVersions.where(
        (v) =>
            v.package.equalsValue(packageName) &
            v.isModerated.not() &
            v.isAdminDeleted.not(),
      );
      final count = (await visible.count().fetch()) ?? 0;
      final rows = await visible
          .orderBy(
            (v) => [
              (v.createdAt, Order.descending),
              (v.version, Order.descending),
            ],
          )
          .select((v) => (v.version, v.createdAt, v.isRetracted))
          .limit(maxListedDeletionVersions)
          .fetch();
      return (
        recentVersions: [
          for (final (version, createdAt, isRetracted) in rows)
            PackageDeletionVersionOption(
              version: version,
              createdAt: createdAt,
              isRetracted: isRetracted,
            ),
        ],
        totalVisibleCount: count,
      );
    });
  }

  /// Lists deletion requests matching the optional [status] and [package]
  /// filters, ordered newest first.
  ///
  /// Throws [InvalidInputException] if [status] is not a supported value.
  Future<List<Map<String, Object?>>> listRequests({
    String? status,
    String? package,
    bool includeExpired = false,
  }) async {
    if (status != null) {
      InvalidInputException.checkAnyOf(
        status,
        'status',
        PackageDeletionRequestStatus.values,
      );
    }
    final now = clock.now().toUtc();
    final rows = await primaryDatabase.withRetry((db) {
      var query = db.packageDeletionRequests.where((r) => true.asExpr);
      if (status != null) {
        query = query.where((r) => r.status.equalsValue(status));
      }
      if (package != null) {
        query = query.where((r) => r.package.equalsValue(package));
      }
      if (!includeExpired) {
        query = query.where((r) => r.expiresAt > now.asExpr);
      }
      return query.orderBy((r) => [(r.createdAt, Order.descending)]).fetch();
    });

    final userIds = rows.map((r) => r.requestedByUserId).toSet().toList();
    final users = userIds.isEmpty
        ? const <UserRow?>[]
        : await accountBackend.lookupUsersById(userIds);
    final emailByUserId = <String, String?>{
      for (final u in users.nonNulls) u.userId: u.isDeleted ? null : u.email,
    };

    return [
      for (final r in rows)
        _toDebugMap(
          r,
          now: now,
          requestedByEmail: emailByUserId[r.requestedByUserId],
        ),
    ];
  }

  /// Returns full details and live fulfillment-validation diagnostics for
  /// [requestId].
  ///
  /// Throws [NotFoundException] if [requestId] does not exist.
  Future<Map<String, Object?>> getRequestInfo(String requestId) async {
    final now = clock.now().toUtc();
    final req = await primaryDatabase.withRetry(
      (db) => db.packageDeletionRequests.byKey(requestId).fetch(),
    );
    if (req == null) {
      throw NotFoundException.resource('deletion request "$requestId"');
    }

    final requester = await accountBackend.lookupUserById(
      req.requestedByUserId,
    );
    final requesterIsActive =
        requester != null && !requester.isDeleted && !requester.isModerated;
    final pkg = await packageBackend.lookupPackageRow(req.package);
    final requesterIsAdmin =
        requesterIsActive &&
        pkg != null &&
        await packageBackend.isPackageRowAdmin(pkg, req.requestedByUserId);

    final allVersions = pkg == null
        ? const <PackageVersionRow>[]
        : await packageBackend.versionsOfPackage(req.package);
    final versionByName = {for (final v in allVersions) v.version: v};
    final visibleSet = {
      for (final v in allVersions)
        if (v.isVisible) v.version,
    };
    final snapshotSet = req.snapshotVersions.toSet();
    final addedVersions = visibleSet.difference(snapshotSet).toList()
      ..sort(_compareVersions);
    final removedVersions = snapshotSet.difference(visibleSet).toList()
      ..sort(_compareVersions);

    final blockingReasons = <String>[];
    if (req.status != PackageDeletionRequestStatus.pending) {
      blockingReasons.add('Request status is "${req.status}", not "pending".');
    }
    if (req.isExpiredAt(now)) {
      blockingReasons.add('Request has expired.');
    }
    if (!requesterIsActive) {
      blockingReasons.add(
        'Requester account is missing, deleted, or moderated.',
      );
    }
    if (pkg == null) {
      blockingReasons.add('Package "${req.package}" does not exist.');
    } else if (pkg.isNotVisible) {
      blockingReasons.add('Package "${req.package}" is not visible.');
    } else if (!requesterIsAdmin) {
      blockingReasons.add(
        'Requester is no longer an administrator of "${req.package}".',
      );
    }

    final requestedVersions = req.versions;
    if (pkg != null && pkg.isVisible) {
      if (requestedVersions == null) {
        if (addedVersions.isNotEmpty) {
          blockingReasons.add(
            'New visible versions appeared after the request: '
            '${addedVersions.join(', ')}.',
          );
        }
      } else {
        final unavailable = requestedVersions
            .where((v) => !visibleSet.contains(v))
            .toList();
        if (unavailable.isNotEmpty) {
          blockingReasons.add(
            'Requested versions are missing or not visible: '
            '${unavailable.join(', ')}.',
          );
        }
        if (visibleSet.difference(requestedVersions.toSet()).isEmpty) {
          blockingReasons.add(
            'Deleting the requested versions would leave no visible versions.',
          );
        }
      }
    }

    return {
      'request': _toDebugMap(
        req,
        now: now,
        requestedByEmail: requester == null || requester.isDeleted
            ? null
            : requester.email,
      ),
      'validation': {
        'canFulfill': blockingReasons.isEmpty,
        'blockingReasons': blockingReasons,
        'requesterIsActive': requesterIsActive,
        'requesterIsAdmin': requesterIsAdmin,
        'packageExists': pkg != null,
        if (pkg != null) ...{
          'packageIsVisible': pkg.isVisible,
          'publisherId': pkg.publisherId,
          'packageCreatedAt': pkg.createdAt.toIso8601String(),
          'packageWithin48HoursAtRequest': isWithinDeletionPolicyWindow(
            pkg.createdAt,
            req.createdAt,
          ),
          'likesCount': pkg.likesCount,
          'downloadCount30Days': downloadCountsBackend.lookup30DaysTotalCounts(
            pkg.name,
          ),
          'currentVisibleVersionsCount': visibleSet.length,
          'versionsAddedSinceRequest': addedVersions,
          'versionsRemovedSinceRequest': removedVersions,
        },
        if (requestedVersions != null)
          'requestedVersions': [
            for (final v in requestedVersions)
              {
                'version': v,
                'exists': versionByName.containsKey(v),
                if (versionByName[v] case final row?) ...{
                  'isVisible': row.isVisible,
                  'isRetracted': row.isRetracted,
                  'createdAt': row.createdAt.toIso8601String(),
                  'within48HoursAtRequest': isWithinDeletionPolicyWindow(
                    row.createdAt,
                    req.createdAt,
                  ),
                },
              },
          ],
      },
    };
  }

  /// Validates and fulfills pending deletion request [requestId] by
  /// soft-deleting the requested package or versions and marking the request
  /// `fulfilled`.
  ///
  /// Throws [NotFoundException] if the request or package does not exist,
  /// [InvalidInputException] if [expectedPackage] or [expectedVersions] does
  /// not match the stored request, and [ConflictException] if the request is
  /// not pending, has expired, the requester is no longer an active package
  /// administrator, new versions appeared since a whole-package request, or a
  /// version-scoped request cannot be applied cleanly.
  Future<Map<String, Object?>> fulfillRequest({
    required String requestId,
    required String expectedPackage,
    List<String>? expectedVersions,
    required SupportAgent admin,
  }) async {
    final canonicalExpectedVersions = expectedVersions == null
        ? null
        : _canonicalizeExpectedVersions(expectedVersions);

    final [currentDartSdk, currentFlutterSdk] = await Future.wait([
      getCachedDartSdkVersion(lastKnownStable: toolStableDartSdkVersion),
      getCachedFlutterSdkVersion(lastKnownStable: toolStableFlutterSdkVersion),
    ]);

    final outcome = await primaryDatabase.transactWithRetry(serializable: true, (
      db,
    ) async {
      final now = clock.now().toUtc();
      final req = await db.packageDeletionRequests.byKey(requestId).fetch();
      if (req == null) {
        throw NotFoundException.resource('deletion request "$requestId"');
      }
      InvalidInputException.check(
        req.package == expectedPackage,
        'Deletion request "$requestId" is for package "${req.package}", '
        'not "$expectedPackage".',
      );
      final requestedVersions = req.versions;
      if (canonicalExpectedVersions != null) {
        if (requestedVersions == null) {
          throw InvalidInputException(
            'Deletion request "$requestId" targets the entire package; '
            'omit `versions`.',
          );
        }
        if (!const SetEquality<String>().equals(
          canonicalExpectedVersions,
          requestedVersions.toSet(),
        )) {
          throw InvalidInputException(
            'Provided `versions` do not match deletion request "$requestId" '
            '(${requestedVersions.join(', ')}).',
          );
        }
      }

      if (req.status != PackageDeletionRequestStatus.pending) {
        throw ConflictException.deletionRequestConflict(
          'Deletion request "$requestId" is not pending '
          '(status: ${req.status}).',
        );
      }
      if (req.isExpiredAt(now)) {
        throw ConflictException.deletionRequestConflict(
          'Deletion request "$requestId" has expired.',
        );
      }

      final requester = await db.users.byKey(req.requestedByUserId).fetch();
      if (requester == null || requester.isDeleted || requester.isModerated) {
        throw ConflictException.deletionRequestConflict(
          'Requester account for deletion request "$requestId" is missing, '
          'deleted, or moderated.',
        );
      }

      final pkg = await db.packages.byKey(req.package).fetch();
      if (pkg == null) {
        throw NotFoundException.resource('package "${req.package}"');
      }
      if (pkg.isNotVisible) {
        throw ConflictException.deletionRequestConflict(
          'Package "${req.package}" is already hidden (moderated or deleted).',
        );
      }
      if (!await packageBackend.isPackageRowAdmin(
        pkg,
        req.requestedByUserId,
        db: db,
      )) {
        throw ConflictException.deletionRequestConflict(
          'Requester is no longer an administrator of package "${req.package}".',
        );
      }

      final visibleVersionNames =
          (await db.packageVersions
                  .where(
                    (v) =>
                        v.package.equalsValue(req.package) &
                        v.isModerated.not() &
                        v.isAdminDeleted.not(),
                  )
                  .select((v) => (v.version,))
                  .fetch())
              .toSet();

      if (requestedVersions == null) {
        final added =
            visibleVersionNames
                .difference(req.snapshotVersions.toSet())
                .toList()
              ..sort(_compareVersions);
        if (added.isNotEmpty) {
          throw ConflictException.deletionRequestConflict(
            'New visible versions were added to "${req.package}" after '
            'request "$requestId" was submitted: ${added.join(', ')}. '
            'Ask the administrator to submit a new request, or use '
            '`package-delete` directly if deleting them is intentional.',
          );
        }
        await packageBackend.updatePackageInTx(db, pkg, isAdminDeleted: true);
      } else {
        final unavailable = requestedVersions
            .where((v) => !visibleVersionNames.contains(v))
            .toList();
        if (unavailable.isNotEmpty) {
          throw ConflictException.deletionRequestConflict(
            'Requested versions of "${req.package}" are missing or already '
            'hidden: ${unavailable.join(', ')}.',
          );
        }
        if (visibleVersionNames.difference(requestedVersions.toSet()).isEmpty) {
          throw ConflictException.deletionRequestConflict(
            'Deleting the requested versions of "${req.package}" would leave '
            'no visible versions. Delete the entire package instead.',
          );
        }
        for (final version in requestedVersions) {
          await db.packageVersions
              .byKey(req.package, version)
              .update(
                (_, set) => set(
                  isAdminDeleted: true.asExpr,
                  adminDeletedAt: now.asExpr,
                ),
              )
              .execute();
        }
        await packageBackend.refreshLatestVersions(
          db,
          req.package,
          dartSdkVersion: currentDartSdk.semanticVersion,
          flutterSdkVersion: currentFlutterSdk.semanticVersion,
          force: true,
        );
      }

      await db.packageDeletionRequests
          .byKey(requestId)
          .update(
            (_, set) => set(
              status: PackageDeletionRequestStatus.fulfilled.asExpr,
              resolvedAt: now.asExpr,
              resolvedBy: admin.agentId.asExpr,
            ),
          )
          .execute();

      await auditBackend.upsertIntoSql(
        db,
        await AuditLogEntry.packageDeletionRequestFulfilled(
          agent: admin,
          requestedByUserId: req.requestedByUserId,
          package: req.package,
          publisherId: pkg.publisherId,
          requestId: requestId,
          versions: requestedVersions,
        ),
      );

      final updatedReq = (await db.packageDeletionRequests
          .byKey(requestId)
          .fetch())!;
      return (
        request: updatedReq,
        previousLatestVersion: pkg.latestVersion,
        requesterEmail: requester.email,
        now: now,
      );
    });

    final req = outcome.request;
    await triggerPackagePostUpdates(
      req.package,
      exportForceDelete: true,
    ).future;
    final deletedVersions = req.versions;
    if (deletedVersions == null) {
      await purgeScorecardData(
        req.package,
        outcome.previousLatestVersion,
        isLatest: true,
      );
    } else {
      for (final version in deletedVersions) {
        await purgeScorecardData(req.package, version, isLatest: true);
      }
    }

    return {
      'request': _toDebugMap(
        req,
        now: outcome.now,
        requestedByEmail: outcome.requesterEmail,
      ),
      'deleted': {
        'package': req.package,
        'scope': req.isWholePackage
            ? api.PackageDeletionScope.package
            : api.PackageDeletionScope.versions,
        if (deletedVersions != null) 'versions': deletedVersions,
      },
    };
  }

  /// Marks pending deletion request [requestId] as `rejected`.
  ///
  /// Expired pending requests may also be rejected so operators can close them
  /// explicitly before the cleanup task deletes them.
  ///
  /// Throws [NotFoundException] if [requestId] does not exist,
  /// [InvalidInputException] if [expectedPackage] does not match, and
  /// [ConflictException] if the request is not pending.
  Future<Map<String, Object?>> rejectRequest({
    required String requestId,
    required String expectedPackage,
    required SupportAgent admin,
  }) async {
    final outcome = await primaryDatabase.transactWithRetry(
      serializable: true,
      (db) async {
        final now = clock.now().toUtc();
        final req = await db.packageDeletionRequests.byKey(requestId).fetch();
        if (req == null) {
          throw NotFoundException.resource('deletion request "$requestId"');
        }
        InvalidInputException.check(
          req.package == expectedPackage,
          'Deletion request "$requestId" is for package "${req.package}", '
          'not "$expectedPackage".',
        );
        if (req.status != PackageDeletionRequestStatus.pending) {
          throw ConflictException.deletionRequestConflict(
            'Deletion request "$requestId" is not pending '
            '(status: ${req.status}).',
          );
        }

        final pkg = await db.packages.byKey(req.package).fetch();
        final requester = await db.users.byKey(req.requestedByUserId).fetch();

        await db.packageDeletionRequests
            .byKey(requestId)
            .update(
              (_, set) => set(
                status: PackageDeletionRequestStatus.rejected.asExpr,
                resolvedAt: now.asExpr,
                resolvedBy: admin.agentId.asExpr,
              ),
            )
            .execute();

        await auditBackend.upsertIntoSql(
          db,
          await AuditLogEntry.packageDeletionRequestRejected(
            agent: admin,
            requestedByUserId: req.requestedByUserId,
            package: req.package,
            publisherId: pkg?.publisherId,
            requestId: requestId,
            versions: req.versions,
          ),
        );

        final updatedReq = (await db.packageDeletionRequests
            .byKey(requestId)
            .fetch())!;
        return (
          request: updatedReq,
          requesterEmail: requester == null || requester.isDeleted
              ? null
              : requester.email,
          now: now,
        );
      },
    );

    return {
      'request': _toDebugMap(
        outcome.request,
        now: outcome.now,
        requestedByEmail: outcome.requesterEmail,
      ),
    };
  }

  /// Deletes expired [PackageDeletionRequest] rows and returns the count
  /// deleted.
  Future<int> deleteExpiredRequests() async {
    final now = clock.now().toUtc();
    final deleted = await primaryDatabase.withRetry(
      (db) => db.packageDeletionRequests
          .where((r) => r.expiresAt <= now.asExpr)
          .delete()
          .returnDeleted()
          .executeAndFetch(),
    );
    return deleted.length;
  }

  /// Replaces references to [fromUserId] with [toUserId] during user merging.
  Future<void> replaceUserId(String fromUserId, String toUserId) async {
    await primaryDatabase.transactWithRetry(serializable: true, (db) async {
      await db.packageDeletionRequests
          .where((r) => r.requestedByUserId.equalsValue(fromUserId))
          .update((_, set) => set(requestedByUserId: toUserId.asExpr))
          .execute();
      await db.packageDeletionRequests
          .where((r) => r.resolvedBy.equalsValue(fromUserId))
          .update((_, set) => set(resolvedBy: toUserId.asExpr))
          .execute();
    });
  }

  /// Removes deletion requests submitted by [userId] and clears [userId] from
  /// `resolvedBy` on other requests during user deletion.
  Future<void> removeUser(String userId) async {
    await primaryDatabase.transactWithRetry(serializable: true, (db) async {
      await db.packageDeletionRequests
          .where((r) => r.requestedByUserId.equalsValue(userId))
          .delete()
          .execute();
      await db.packageDeletionRequests
          .where((r) => r.resolvedBy.equalsValue(userId))
          .update((_, set) => set(resolvedBy: (null as String?).asExpr))
          .execute();
    });
  }

  Future<void> _rollbackUnsentRequest(
    String requestId,
    String auditRecordId,
  ) async {
    try {
      await primaryDatabase.transactWithRetry((db) async {
        final deleted = await db.packageDeletionRequests
            .where(
              (r) =>
                  r.id.equalsValue(requestId) &
                  r.status.equalsValue(PackageDeletionRequestStatus.pending),
            )
            .delete()
            .returnDeleted()
            .executeAndFetch();
        if (deleted.isNotEmpty) {
          await db.auditLogRecords.delete(auditRecordId).execute();
        }
      });
    } catch (e, st) {
      _logger.severe(
        'Failed to roll back unsent deletion request $requestId.',
        e,
        st,
      );
    }
  }
}

Set<String> _canonicalizeExpectedVersions(List<String> versions) {
  final result = <String>{};
  for (final raw in versions) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) continue;
    final canonical = canonicalizeVersion(trimmed);
    if (canonical == null) {
      throw InvalidInputException.canonicalizeVersionError(trimmed);
    }
    result.add(canonical);
  }
  InvalidInputException.check(
    result.isNotEmpty,
    '`versions` must contain at least one version when specified.',
  );
  return result;
}

int _compareVersions(String a, String b) {
  final va = Version.parse(a);
  final vb = Version.parse(b);
  final c = va.compareTo(vb);
  return c != 0 ? c : a.compareTo(b);
}

String _windowLabel(DateTime publishedAt, DateTime referenceTime) =>
    isWithinDeletionPolicyWindow(publishedAt, referenceTime)
    ? 'within 48 hours'
    : 'older than 48 hours';

String _buildSupportEmailBody({
  required PackageDeletionRequest request,
  required PackageRow package,
  required String requesterEmail,
  required String categoryLabel,
  required String reason,
  required Map<String, ({DateTime createdAt, bool isRetracted})>
  visibleByVersion,
  required int otherAdminsCount,
  required int? downloads30Days,
}) {
  final pkgUrl = urls.pkgPageUrl(package.name, includeHost: true);
  final adminUrl =
      '${urls.pkgAdminUrl(package.name, includeHost: true)}#request-deletion';
  final versions = request.versions;
  final scopeLines = <String>[
    if (versions == null)
      'Scope: entire package (${visibleByVersion.length} visible '
          '${visibleByVersion.length == 1 ? 'version' : 'versions'})'
    else ...[
      'Scope: specific versions (${versions.length} of '
          '${visibleByVersion.length} visible versions)',
      for (final v in versions)
        () {
          final info = visibleByVersion[v]!;
          final retracted = info.isRetracted ? ', retracted' : '';
          return '- $v (published ${info.createdAt.toIso8601String()}, '
              '${_windowLabel(info.createdAt, request.createdAt)}$retracted)';
        }(),
    ],
  ];

  return <String>[
    'New package deletion request received on '
        '${request.createdAt.toIso8601String()}: ${request.id}',
    [
      'Package: ${package.name} ($pkgUrl)',
      if (package.publisherId != null) 'Publisher: ${package.publisherId}',
      'Package created: ${package.createdAt.toIso8601String()} '
          '(${_windowLabel(package.createdAt, request.createdAt)})',
      ...scopeLines,
      'Requested by: $requesterEmail (authenticated package administrator)',
      'Other administrators notified: $otherAdminsCount',
      'Likes: ${package.likesCount}',
      'Downloads (30 days): ${downloads30Days ?? 'unavailable'}',
      'Category: $categoryLabel (${request.reasonCategory})',
    ].join('\n'),
    'Reason:\n---\n$reason\n---',
    'This request will be reviewed by the pub.dev support team in accordance '
        'with https://pub.dev/policy.',
    'To withdraw this request, visit $adminUrl',
    '[package-deletion-request]',
  ].join('\n\n');
}

api.PackageDeletionRequestInfo _toApiInfo(PackageDeletionRequest row) {
  final versions = row.versions;
  return api.PackageDeletionRequestInfo(
    id: row.id,
    package: row.package,
    scope: versions == null
        ? api.PackageDeletionScope.package
        : api.PackageDeletionScope.versions,
    versions: versions,
    reasonCategory: row.reasonCategory,
    status: row.status,
    createdAt: row.createdAt,
    expiresAt: row.expiresAt,
    resolvedAt: row.resolvedAt,
  );
}

Map<String, Object?> _toDebugMap(
  PackageDeletionRequest row, {
  required DateTime now,
  required String? requestedByEmail,
}) {
  final versions = row.versions;
  return {
    'id': row.id,
    'package': row.package,
    'scope': versions == null
        ? api.PackageDeletionScope.package
        : api.PackageDeletionScope.versions,
    if (versions != null) 'versions': versions,
    'snapshotVersionsCount': row.snapshotVersions.length,
    'reasonCategory': row.reasonCategory,
    'status': row.status,
    'requestedByUserId': row.requestedByUserId,
    'requestedByEmail': requestedByEmail,
    'createdAt': row.createdAt.toIso8601String(),
    if (row.resolvedAt != null) 'resolvedAt': row.resolvedAt!.toIso8601String(),
    if (row.resolvedBy != null) 'resolvedBy': row.resolvedBy,
    'expiresAt': row.expiresAt.toIso8601String(),
    'isExpired': row.isExpiredAt(now),
  };
}
