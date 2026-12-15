// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:_pub_shared/data/package_api.dart' as api;
import 'package:_pub_shared/utils/sdk_version_cache.dart';
import 'package:clock/clock.dart';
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
import '../service/email/email_sender.dart';
import '../service/email/email_templates.dart';
import '../shared/exceptions.dart';
import '../shared/urls.dart' as urls;
import '../shared/utils.dart' show canonicalizeVersion, createUuid;
import '../shared/versions.dart';
import 'backend.dart';

final _logger = Logger('pub.package.deletion_request');

/// Retention period for package-deletion [SupportRequest] rows, matching the
/// default audit log retention window.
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

const _packageSubjectPrefix = 'package:';

/// Structured `data_json` payload for a [SupportRequest] with kind
/// [SupportRequestKind.packageDeletion].
final class PackageDeletionRequestData {
  /// Canonical versions to delete, or `null` when requesting deletion of the
  /// entire package.
  final List<String>? versions;

  /// All visible version strings when the request was submitted.
  final List<String> snapshotVersions;

  /// One of [api.PackageDeletionReasonCategory.values].
  final String reasonCategory;

  PackageDeletionRequestData({
    required List<String>? versions,
    required List<String> snapshotVersions,
    required this.reasonCategory,
  }) : versions = versions == null ? null : List<String>.unmodifiable(versions),
       snapshotVersions = List<String>.unmodifiable(snapshotVersions);

  /// Whether this request targets the entire package rather than specific
  /// versions.
  bool get isWholePackage => versions == null;

  /// Decodes a payload from a [SupportRequest.dataJson] value.
  ///
  /// Throws a [FormatException] if [value] is not a valid deletion-request
  /// payload, including a missing or inconsistent `scope` field.
  factory PackageDeletionRequestData.fromJson(Object? value) {
    if (value is! Map) {
      throw const FormatException(
        'Expected a JSON object for package deletion request data.',
      );
    }
    final scope = value['scope'];
    final rawVersions = value['versions'];
    final rawSnapshot = value['snapshotVersions'];
    final reasonCategory = value['reasonCategory'];
    if (rawSnapshot is! List ||
        rawSnapshot.any((e) => e is! String) ||
        reasonCategory is! String) {
      throw const FormatException(
        'Invalid package deletion request payload fields.',
      );
    }
    final List<String>? versions;
    switch (scope) {
      case api.PackageDeletionScope.package:
        if (rawVersions != null) {
          throw const FormatException(
            'Whole-package deletion request must not specify versions.',
          );
        }
        versions = null;
      case api.PackageDeletionScope.versions:
        if (rawVersions is! List ||
            rawVersions.isEmpty ||
            rawVersions.any((e) => e is! String)) {
          throw const FormatException(
            'Version-scoped deletion request must specify non-empty versions.',
          );
        }
        versions = rawVersions.cast<String>();
      default:
        throw FormatException(
          'Unknown package deletion request scope: "$scope".',
        );
    }
    return PackageDeletionRequestData(
      versions: versions,
      snapshotVersions: rawSnapshot.cast<String>(),
      reasonCategory: reasonCategory,
    );
  }

  /// Encodes this payload for storage in [SupportRequest.dataJson].
  Map<String, Object?> toJson() => {
    'scope': isWholePackage
        ? api.PackageDeletionScope.package
        : api.PackageDeletionScope.versions,
    if (versions != null) 'versions': List<String>.of(versions!),
    'snapshotVersions': List<String>.of(snapshotVersions),
    'reasonCategory': reasonCategory,
  };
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
  /// The pending support-request row.
  final SupportRequest request;

  /// The decoded deletion-request payload.
  final PackageDeletionRequestData data;

  /// The requester's email address, or `null` if unavailable.
  final String? requestedByEmail;

  PendingPackageDeletionRequestView({
    required this.request,
    required this.data,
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
      final subject = _packageSubject(packageName);
      final existing = await db.supportRequests
          .where(
            (r) =>
                r.subject.equalsValue(subject) &
                r.kind.equalsValue(SupportRequestKind.packageDeletion) &
                r.status.equalsValue(SupportRequestStatus.pending) &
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

      final data = PackageDeletionRequestData(
        versions: canonicalRequestedVersions,
        snapshotVersions: snapshotVersions,
        reasonCategory: body.reasonCategory,
      );
      await db.supportRequests
          .insertValue(
            id: requestId,
            kind: SupportRequestKind.packageDeletion,
            subject: subject,
            requestedByUserId: user.userId,
            dataJson: JsonValue(data.toJson()),
            status: SupportRequestStatus.pending,
            createdAt: now,
            resolvedAt: null,
            resolvedBy: null,
            expiresAt: expiresAt,
          )
          .execute();
      await auditBackend.upsertIntoSql(db, auditEntry);

      final row = (await db.supportRequests.byKey(requestId).fetch())!;
      return (
        request: row,
        data: data,
        package: pkg,
        visibleByVersion: visibleByVersion,
        auditRecordId: auditEntry.id!,
      );
    });

    final req = created.request;
    final data = created.data;
    final pkg = created.package;
    final categoryLabel =
        api.PackageDeletionReasonCategory.labels[data.reasonCategory] ??
        data.reasonCategory;
    try {
      final otherAdminEmails = await _listOtherAdminEmails(
        pkg.name,
        pkg.publisherId,
        excludeEmail: userEmail!,
      );

      final downloads30Days = downloadCountsBackend.lookup30DaysTotalCounts(
        pkg.name,
      );
      final supportBody = _buildSupportEmailBody(
        request: req,
        data: data,
        package: pkg,
        requesterEmail: userEmail,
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
          ccRecipients: [
            EmailAddress(userEmail),
            for (final email in otherAdminEmails) EmailAddress(email),
          ],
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

    return _toApiInfo(req, pkg.name, data);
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

    final outcome = await primaryDatabase.transactWithRetry(
      serializable: true,
      (db) async {
        final pkg = await db.packages.byKey(packageName).fetch();
        if (pkg == null) {
          throw NotFoundException.resource('package "$packageName"');
        }
        if (!await packageBackend.isPackageRowAdmin(pkg, user.userId, db: db)) {
          throw AuthorizationException.userIsNotAdminForPackage(packageName);
        }

        final req = await db.supportRequests.byKey(requestId).fetch();
        if (req == null ||
            req.kind != SupportRequestKind.packageDeletion ||
            req.subject != _packageSubject(packageName)) {
          throw NotFoundException.resource('deletion request "$requestId"');
        }
        final data = _decodeDeletionData(req);
        if (req.status != SupportRequestStatus.pending) {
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

        await db.supportRequests
            .byKey(requestId)
            .update(
              (_, set) => set(
                status: SupportRequestStatus.withdrawn.asExpr,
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
            versions: data.versions,
          ),
        );

        return (
          request: (await db.supportRequests.byKey(requestId).fetch())!,
          data: data,
          publisherId: pkg.publisherId,
        );
      },
    );

    final updated = outcome.request;
    final data = outcome.data;
    final userEmail = user.email;
    if (userEmail != null && isValidEmail(userEmail)) {
      try {
        final otherAdminEmails = await _listOtherAdminEmails(
          packageName,
          outcome.publisherId,
          excludeEmail: userEmail,
        );
        await emailSender.sendMessage(
          createPackageDeletionRequestWithdrawnEmail(
            messageId: createUuid(),
            requestId: updated.id,
            packageName: packageName,
            versions: data.versions,
            withdrawnByEmail: userEmail,
            ccRecipients: [
              EmailAddress(userEmail),
              for (final email in otherAdminEmails) EmailAddress(email),
            ],
          ),
        );
      } catch (e, st) {
        _logger.warning(
          'Failed to send withdrawal email for deletion request '
          '${updated.id} ($packageName).',
          e,
          st,
        );
      }
    }

    return _toApiInfo(updated, packageName, data);
  }

  /// Looks up the active (non-expired) pending deletion request for
  /// [packageName], or `null` if none exists.
  Future<PendingPackageDeletionRequestView?> lookupPendingRequestView(
    String packageName,
  ) async {
    final now = clock.now().toUtc();
    final rows = await primaryDatabase.withRetry(
      (db) => db.supportRequests
          .where(
            (r) =>
                r.subject.equalsValue(_packageSubject(packageName)) &
                r.kind.equalsValue(SupportRequestKind.packageDeletion) &
                r.status.equalsValue(SupportRequestStatus.pending) &
                (r.expiresAt > now.asExpr),
          )
          .orderBy((r) => [(r.createdAt, Order.descending)])
          .limit(1)
          .fetch(),
    );
    if (rows.isEmpty) return null;
    final req = rows.single;
    final data = _decodeDeletionData(req);
    final requester = await accountBackend.lookupUserById(
      req.requestedByUserId,
    );
    return PendingPackageDeletionRequestView(
      request: req,
      data: data,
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
        SupportRequestStatus.values,
      );
    }
    final now = clock.now().toUtc();
    final rows = await primaryDatabase.withRetry((db) {
      var query = db.supportRequests.where(
        (r) => r.kind.equalsValue(SupportRequestKind.packageDeletion),
      );
      if (status != null) {
        query = query.where((r) => r.status.equalsValue(status));
      }
      if (package != null) {
        query = query.where(
          (r) => r.subject.equalsValue(_packageSubject(package)),
        );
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
          packageName: _packageNameOf(r),
          data: _decodeDeletionData(r),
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
      (db) => db.supportRequests.byKey(requestId).fetch(),
    );
    if (req == null || req.kind != SupportRequestKind.packageDeletion) {
      throw NotFoundException.resource('deletion request "$requestId"');
    }
    final packageName = _packageNameOf(req);
    final data = _decodeDeletionData(req);

    final requester = await accountBackend.lookupUserById(
      req.requestedByUserId,
    );
    final requesterIsActive =
        requester != null && !requester.isDeleted && !requester.isModerated;
    final pkg = await packageBackend.lookupPackageRow(packageName);
    final requesterIsAdmin =
        requesterIsActive &&
        pkg != null &&
        await packageBackend.isPackageRowAdmin(pkg, req.requestedByUserId);

    final allVersions = pkg == null
        ? const <PackageVersionRow>[]
        : await packageBackend.versionsOfPackage(packageName);
    final versionByName = {for (final v in allVersions) v.version: v};
    final visibleSet = {
      for (final v in allVersions)
        if (v.isVisible) v.version,
    };
    final snapshotSet = data.snapshotVersions.toSet();
    final addedVersions = visibleSet.difference(snapshotSet).toList()
      ..sort(_compareVersions);
    final removedVersions = snapshotSet.difference(visibleSet).toList()
      ..sort(_compareVersions);

    final blockingReasons = <String>[];
    if (req.status != SupportRequestStatus.pending) {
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
      blockingReasons.add('Package "$packageName" does not exist.');
    } else if (pkg.isNotVisible) {
      blockingReasons.add('Package "$packageName" is not visible.');
    } else if (!requesterIsAdmin) {
      blockingReasons.add(
        'Requester is no longer an administrator of "$packageName".',
      );
    }

    final requestedVersions = data.versions;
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
        packageName: packageName,
        data: data,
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
  /// Throws [NotFoundException] if the request or package does not exist, and
  /// [ConflictException] if the request is not pending, has expired, the
  /// requester is no longer an active package administrator, new versions
  /// appeared since a whole-package request, or a version-scoped request cannot
  /// be applied cleanly.
  Future<Map<String, Object?>> fulfillRequest({
    required String requestId,
    required SupportAgent admin,
  }) async {
    final [currentDartSdk, currentFlutterSdk] = await Future.wait([
      getCachedDartSdkVersion(lastKnownStable: toolStableDartSdkVersion),
      getCachedFlutterSdkVersion(lastKnownStable: toolStableFlutterSdkVersion),
    ]);

    final outcome = await primaryDatabase.transactWithRetry(serializable: true, (
      db,
    ) async {
      final now = clock.now().toUtc();
      final req = await db.supportRequests.byKey(requestId).fetch();
      if (req == null || req.kind != SupportRequestKind.packageDeletion) {
        throw NotFoundException.resource('deletion request "$requestId"');
      }
      final packageName = _packageNameOf(req);
      final data = _decodeDeletionData(req);
      final requestedVersions = data.versions;

      if (req.status != SupportRequestStatus.pending) {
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

      final pkg = await db.packages.byKey(packageName).fetch();
      if (pkg == null) {
        throw NotFoundException.resource('package "$packageName"');
      }
      if (pkg.isNotVisible) {
        throw ConflictException.deletionRequestConflict(
          'Package "$packageName" is already hidden (moderated or deleted).',
        );
      }
      if (!await packageBackend.isPackageRowAdmin(
        pkg,
        req.requestedByUserId,
        db: db,
      )) {
        throw ConflictException.deletionRequestConflict(
          'Requester is no longer an administrator of package "$packageName".',
        );
      }

      final visibleVersionNames =
          (await db.packageVersions
                  .where(
                    (v) =>
                        v.package.equalsValue(packageName) &
                        v.isModerated.not() &
                        v.isAdminDeleted.not(),
                  )
                  .select((v) => (v.version,))
                  .fetch())
              .toSet();

      if (requestedVersions == null) {
        final added =
            visibleVersionNames
                .difference(data.snapshotVersions.toSet())
                .toList()
              ..sort(_compareVersions);
        if (added.isNotEmpty) {
          throw ConflictException.deletionRequestConflict(
            'New visible versions were added to "$packageName" after '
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
            'Requested versions of "$packageName" are missing or already '
            'hidden: ${unavailable.join(', ')}.',
          );
        }
        if (visibleVersionNames.difference(requestedVersions.toSet()).isEmpty) {
          throw ConflictException.deletionRequestConflict(
            'Deleting the requested versions of "$packageName" would leave '
            'no visible versions. Delete the entire package instead.',
          );
        }
        for (final version in requestedVersions) {
          await db.packageVersions
              .byKey(packageName, version)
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
          packageName,
          dartSdkVersion: currentDartSdk.semanticVersion,
          flutterSdkVersion: currentFlutterSdk.semanticVersion,
          force: true,
        );
      }

      await db.supportRequests
          .byKey(requestId)
          .update(
            (_, set) => set(
              status: SupportRequestStatus.fulfilled.asExpr,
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
          package: packageName,
          publisherId: pkg.publisherId,
          requestId: requestId,
          versions: requestedVersions,
        ),
      );

      final updatedReq = (await db.supportRequests.byKey(requestId).fetch())!;
      return (
        request: updatedReq,
        packageName: packageName,
        data: data,
        previousLatestVersion: pkg.latestVersion,
        requesterEmail: requester.email,
        now: now,
      );
    });

    final req = outcome.request;
    final packageName = outcome.packageName;
    final data = outcome.data;
    await triggerPackagePostUpdates(
      packageName,
      exportForceDelete: true,
    ).future;
    final deletedVersions = data.versions;
    if (deletedVersions == null) {
      await purgeScorecardData(
        packageName,
        outcome.previousLatestVersion,
        isLatest: true,
      );
    } else {
      for (final version in deletedVersions) {
        await purgeScorecardData(packageName, version, isLatest: true);
      }
    }

    return {
      'request': _toDebugMap(
        req,
        packageName: packageName,
        data: data,
        now: outcome.now,
        requestedByEmail: outcome.requesterEmail,
      ),
      'deleted': {
        'package': packageName,
        'scope': data.isWholePackage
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
  /// Throws [NotFoundException] if [requestId] does not exist, and
  /// [ConflictException] if the request is not pending.
  Future<Map<String, Object?>> rejectRequest({
    required String requestId,
    required SupportAgent admin,
  }) async {
    final outcome = await primaryDatabase.transactWithRetry(
      serializable: true,
      (db) async {
        final now = clock.now().toUtc();
        final req = await db.supportRequests.byKey(requestId).fetch();
        if (req == null || req.kind != SupportRequestKind.packageDeletion) {
          throw NotFoundException.resource('deletion request "$requestId"');
        }
        final packageName = _packageNameOf(req);
        final data = _decodeDeletionData(req);
        if (req.status != SupportRequestStatus.pending) {
          throw ConflictException.deletionRequestConflict(
            'Deletion request "$requestId" is not pending '
            '(status: ${req.status}).',
          );
        }

        final pkg = await db.packages.byKey(packageName).fetch();
        final requester = await db.users.byKey(req.requestedByUserId).fetch();

        await db.supportRequests
            .byKey(requestId)
            .update(
              (_, set) => set(
                status: SupportRequestStatus.rejected.asExpr,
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
            package: packageName,
            publisherId: pkg?.publisherId,
            requestId: requestId,
            versions: data.versions,
          ),
        );

        final updatedReq = (await db.supportRequests.byKey(requestId).fetch())!;
        return (
          request: updatedReq,
          packageName: packageName,
          data: data,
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
        packageName: outcome.packageName,
        data: outcome.data,
        now: outcome.now,
        requestedByEmail: outcome.requesterEmail,
      ),
    };
  }

  /// Deletes expired [SupportRequest] rows across all kinds and returns the
  /// count deleted.
  Future<int> deleteExpiredRequests() async {
    final now = clock.now().toUtc();
    final deleted = await primaryDatabase.withRetry(
      (db) => db.supportRequests
          .where((r) => r.expiresAt <= now.asExpr)
          .delete()
          .returnDeleted()
          .executeAndFetch(),
    );
    return deleted.length;
  }

  /// Replaces references to [fromUserId] with [toUserId] across all
  /// [SupportRequest] kinds during user merging.
  Future<void> replaceUserId(String fromUserId, String toUserId) async {
    await primaryDatabase.transactWithRetry(serializable: true, (db) async {
      await db.supportRequests
          .where((r) => r.requestedByUserId.equalsValue(fromUserId))
          .update((_, set) => set(requestedByUserId: toUserId.asExpr))
          .execute();
      await db.supportRequests
          .where((r) => r.resolvedBy.equalsValue(fromUserId))
          .update((_, set) => set(resolvedBy: toUserId.asExpr))
          .execute();
    });
  }

  /// Removes [SupportRequest] rows submitted by [userId] and clears [userId]
  /// from `resolvedBy` on other rows across all kinds during user deletion.
  Future<void> removeUser(String userId) async {
    await primaryDatabase.transactWithRetry(serializable: true, (db) async {
      await db.supportRequests
          .where((r) => r.requestedByUserId.equalsValue(userId))
          .delete()
          .execute();
      await db.supportRequests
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
        final deleted = await db.supportRequests
            .where(
              (r) =>
                  r.id.equalsValue(requestId) &
                  r.kind.equalsValue(SupportRequestKind.packageDeletion) &
                  r.status.equalsValue(SupportRequestStatus.pending),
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

String _packageSubject(String packageName) =>
    '$_packageSubjectPrefix$packageName';

String _packageNameOf(SupportRequest row) {
  if (!row.subject.startsWith(_packageSubjectPrefix) ||
      row.subject.length == _packageSubjectPrefix.length) {
    throw StateError(
      'Expected package subject for deletion request "${row.id}", '
      'got "${row.subject}".',
    );
  }
  return row.subject.substring(_packageSubjectPrefix.length);
}

PackageDeletionRequestData _decodeDeletionData(SupportRequest row) {
  try {
    return PackageDeletionRequestData.fromJson(row.dataJson.value);
  } on FormatException catch (e) {
    // Throw StateError so transactWithRetry unwraps the broken-row invariant
    // immediately instead of retrying a TransactionAbortedException.
    throw StateError(
      'Invalid payload for deletion request "${row.id}": ${e.message}',
    );
  }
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

Future<List<String>> _listOtherAdminEmails(
  String packageName,
  String? publisherId, {
  required String excludeEmail,
}) async {
  final allAdminEmails = await packageBackend
      .listAdminNotificationEmailsForPackage(packageName, publisherId);
  final seen = <String>{excludeEmail.toLowerCase(), 'support@pub.dev'};
  final otherEmails = <String>[];
  for (final email in [...allAdminEmails]..sort()) {
    if (isValidEmail(email) && seen.add(email.toLowerCase())) {
      otherEmails.add(email);
    }
  }
  return otherEmails;
}

String _buildSupportEmailBody({
  required SupportRequest request,
  required PackageDeletionRequestData data,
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
  final versions = data.versions;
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
      'Other administrators copied: $otherAdminsCount',
      'Likes: ${package.likesCount}',
      'Downloads (30 days): ${downloads30Days ?? 'unavailable'}',
      'Category: $categoryLabel (${data.reasonCategory})',
    ].join('\n'),
    'Reason:\n---\n$reason\n---',
    'This request will be reviewed by the pub.dev support team in accordance '
        'with https://pub.dev/policy.',
    'Any administrator of ${package.name} can review or withdraw this request '
        'before it is processed:\n$adminUrl',
    '[package-deletion-request]',
  ].join('\n\n');
}

api.PackageDeletionRequestInfo _toApiInfo(
  SupportRequest row,
  String packageName,
  PackageDeletionRequestData data,
) {
  final versions = data.versions;
  return api.PackageDeletionRequestInfo(
    id: row.id,
    package: packageName,
    scope: versions == null
        ? api.PackageDeletionScope.package
        : api.PackageDeletionScope.versions,
    versions: versions,
    reasonCategory: data.reasonCategory,
    status: row.status,
    createdAt: row.createdAt,
    expiresAt: row.expiresAt,
    resolvedAt: row.resolvedAt,
  );
}

Map<String, Object?> _toDebugMap(
  SupportRequest row, {
  required String packageName,
  required PackageDeletionRequestData data,
  required DateTime now,
  required String? requestedByEmail,
}) {
  final versions = data.versions;
  return {
    'id': row.id,
    'package': packageName,
    'scope': versions == null
        ? api.PackageDeletionScope.package
        : api.PackageDeletionScope.versions,
    if (versions != null) 'versions': versions,
    'snapshotVersionsCount': data.snapshotVersions.length,
    'reasonCategory': data.reasonCategory,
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
