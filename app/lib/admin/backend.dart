// Copyright (c) 2019, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';

import 'package:_pub_shared/data/admin_api.dart' as api;
import 'package:_pub_shared/data/package_api.dart';
import 'package:_pub_shared/search/tags.dart';
import 'package:_pub_shared/utils/sdk_version_cache.dart';
import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:convert/convert.dart';
import 'package:gcloud/service_scope.dart' as ss;
import 'package:logging/logging.dart';
import 'package:meta/meta.dart';
import 'package:pool/pool.dart';
import 'package:typed_sql/typed_sql.dart';
import 'package:ulid/ulid.dart';

import '../account/backend.dart';
import '../account/consent_backend.dart';
import '../account/like_backend.dart';
import '../account/models.dart';
import '../admin/models.dart' hide ModerationActionLog;
import '../admin/models.dart' as models show ModerationActionLog;
import '../audit/backend.dart';
import '../audit/models.dart';
import '../database/database.dart';
import '../database/schema.dart';
import '../package/backend.dart'
    show checkPackageVersionParams, packageBackend, triggerPackagePostUpdates;
import '../package/models.dart';
import '../publisher/backend.dart';
import '../publisher/models.dart';
import '../scorecard/backend.dart';
import '../service/email/email_templates.dart';
import '../shared/configuration.dart';
import '../shared/datastore.dart';
import '../shared/exceptions.dart';
import '../shared/versions.dart';
import 'actions/actions.dart' show AdminAction;
import 'tools/delete_all_staging.dart';
import 'tools/list_tools.dart';
import 'tools/recent_uploaders.dart';
import 'tools/user_merger.dart';

final _logger = Logger('pub.admin.backend');
final _continuationCodec = utf8.fuse(hex);

/// Sets the admin backend service.
void registerAdminBackend(AdminBackend backend) =>
    ss.register(#_adminBackend, backend);

/// The active admin backend service.
AdminBackend get adminBackend => ss.lookup(#_adminBackend) as AdminBackend;

typedef Tool = Future<String> Function(List<String> args);

final Map<String, Tool> availableTools = {
  'delete-all-staging': executeDeleteAllStaging,
  'recent-uploaders': executeRecentUploaders,
  'user-merger': executeUserMergerTool,
  'list-tools': executeListTools,
};

/// Represents the backend for the admin handling and authentication.
class AdminBackend {
  final DatastoreDB _db;
  final _ulidFactory = UlidFactory(monotonic: true);
  AdminBackend(this._db);

  /// Executes a [tool] with the [args].
  ///
  /// NOTE: This method allows old command-line tools to be used via the
  /// admin API, but it should only be used as a temporary measure.
  /// Tools should be either removed or migrated to proper top-level API endpoints.
  Future<String> executeTool(String tool, List<String> args) async {
    await requireAuthenticatedAdmin(AdminPermission.executeTool);
    final toolFunction = availableTools[tool] ?? executeListTools;
    return await toolFunction(args);
  }

  /// List users.
  Future<api.AdminListUsersResponse> listUsers({
    String? email,
    String? oauthUserId,
    String? continuationToken,
    int limit = 1000,
  }) async {
    InvalidInputException.checkRange(limit, 'limit', minimum: 1, maximum: 1000);
    await requireAuthenticatedAdmin(AdminPermission.listUsers);

    String? lastId;
    if (email != null) {
      InvalidInputException.checkNull(oauthUserId, '?ouid=');
      InvalidInputException.checkNull(continuationToken, '?ct=');
    } else if (oauthUserId != null) {
      InvalidInputException.checkNull(continuationToken, '?ct=');
    } else if (continuationToken != null) {
      try {
        lastId = _continuationCodec.decode(continuationToken);
      } on FormatException catch (_) {
        throw InvalidInputException.continuationParseError();
      }
      InvalidInputException.checkNotNull(lastId, '?ct=');
    }

    final users = await primaryDatabase.withRetry(
      (db) => db.users
          .where((u) {
            var condition = true.asExpr;
            if (email != null) {
              condition = condition & u.email.equalsValue(email).asNotNull();
            }
            if (oauthUserId != null) {
              condition =
                  condition &
                  u.oauthUserId.equalsValue(oauthUserId).asNotNull();
            }
            if (lastId != null) {
              condition = condition & (u.userId > lastId.asExpr);
            }
            return condition;
          })
          .orderBy((u) => [(u.userId, Order.ascending)])
          .limit(limit)
          .fetch(),
    );
    // We may return a page with users less than a limit, but we always
    // set the continuation token to the correct value.
    final newContinuationToken = users.length < limit
        ? null
        : _continuationCodec.encode(users.last.userId);

    return api.AdminListUsersResponse(
      users: _convertUserRows(users),
      continuationToken: newContinuationToken,
    );
  }

  /// Removes user from the Datastore and updates the packages and other
  /// entities they may have controlled.
  ///
  /// Verifies the current authenticated user for admin permissions.
  Future<void> removeUser(String userId) async {
    final caller = await requireAuthenticatedAdmin(AdminPermission.removeUsers);
    final user = await accountBackend.lookupUserById(userId);
    if (user == null) return;
    if (user.isDeleted) return;
    _logger.info(
      '${caller.displayId}) initiated the delete '
      'of ${user.userId} (${user.email})',
    );
    await _removeUser(user);
  }

  /// Removes user from the Datastore and updates the packages and other
  /// entities they may have controlled.
  Future<void> _removeUser(UserRow user) async {
    // Package.uploaders
    final pool = Pool(10);
    final futures = <Future>[];
    final pkgQuery = _db.query<Package>()..filter('uploaders =', user.userId);
    await for (final p in pkgQuery.run()) {
      final f = pool.withResource(
        () => _removeUploaderFromPackage(p.key, user.userId),
      );
      futures.add(f);
    }
    await Future.wait(futures);
    await pool.close();

    // PublisherMember
    // Publisher.contactEmail
    final memberQuery = _db.query<PublisherMember>()
      ..filter('userId =', user.userId);
    await for (final m in memberQuery.run()) {
      await _removeMember(user, m);
    }

    // Like
    await _removeAndDecrementLikes(user);

    // User
    // OAuthUserID
    // TODO: consider deleting User if there are no other references to it
    await _markUserDeleted(user);
  }

  // Remove like entities and decrement likes count on all packages liked by [user].
  Future<void> _removeAndDecrementLikes(UserRow user) async {
    final pool = Pool(5);
    final futures = <Future>[];
    for (final like in await likeBackend.listPackageLikes(user.userId)) {
      final f = pool.withResource(
        () => likeBackend.unlikePackage(user.userId, like.package!),
      );
      futures.add(f);
    }
    await Future.wait(futures);
    await pool.close();
  }

  Future<void> _removeUploaderFromPackage(Key pkgKey, String userId) async {
    final updated = await withRetryTransaction(_db, (tx) async {
      final p = await tx.lookupValue<Package>(pkgKey);
      p.removeUploader(userId);
      if (p.uploaders!.isEmpty) {
        p.isDiscontinued = true;
      }
      p.updated = clock.now().toUtc();
      tx.insert(p);
      return p;
    });
    await packageBackend.mirrorPackageToSql(updated);
  }

  Future<void> _removeMember(UserRow user, PublisherMember member) async {
    final seniorMember = await _remainingSeniorMember(
      member.publisherKey,
      member.userId!,
    );
    await withRetryTransaction(_db, (tx) async {
      final p = await tx.lookupValue<Publisher>(member.publisherKey);
      // bump the publisher, the SQL mirror uses it to detect stale writes
      p.updated = clock.now().toUtc();
      if (seniorMember == null) {
        p.isAbandoned = true;
        p.contactEmail = null;
        // TODO: consider deleting Publisher if there are no other references to it
      } else if (p.contactEmail == user.email) {
        final seniorUser = await accountBackend.lookupUserById(
          seniorMember.userId!,
        );
        p.contactEmail = seniorUser!.email;
      }
      tx.queueMutations(inserts: [p], deletes: [member.key]);
    });
    await publisherBackend.mirrorPublisherToSql(member.publisherId);
    if (seniorMember == null) {
      // mark packages under the publisher discontinued
      final query = _db.query<Package>()
        ..filter('publisherId =', member.publisherId);
      final pool = Pool(4);
      final futures = <Future>[];
      await for (final package in query.run()) {
        if (package.isDiscontinued) continue;
        final f = pool.withResource(() async {
          final updated = await withRetryTransaction(_db, (tx) async {
            final p = await tx.lookupValue<Package>(package.key);
            p.isDiscontinued = true;
            p.updated = clock.now().toUtc();
            tx.insert(p);
            return p;
          });
          await packageBackend.mirrorPackageToSql(updated);
        });
        futures.add(f);
      }
      await Future.wait(futures);
      await pool.close();
    }
  }

  /// Returns the member of the publisher that (a) is not removed,
  /// (b) preferably is an admin, and (c) is member of the publisher for the
  /// longest time.
  ///
  /// If there are no more admins left, the "oldest" non-admin member is returned.
  Future<PublisherMember?> _remainingSeniorMember(
    Key publisherKey,
    String excludeUserId,
  ) async {
    final otherMembers = await _db
        .query<PublisherMember>(ancestorKey: publisherKey)
        .run()
        .where((m) => m.userId != excludeUserId)
        .toList();

    if (otherMembers.isEmpty) return null;

    // sort admins in the front, and on equal level sort by created time
    otherMembers.sort((a, b) {
      if (a.role == b.role) return a.created!.compareTo(b.created!);
      if (a.role == PublisherMemberRole.admin) return -1;
      if (b.role == PublisherMemberRole.admin) return 1;
      return a.created!.compareTo(b.created!);
    });

    return otherMembers.first;
  }

  Future<void> _markUserDeleted(UserRow user) async {
    final u = await withRetryTransaction(_db, (tx) async {
      final u = await tx.lookupValue<User>(
        _db.emptyKey.append(User, id: user.userId),
      );
      final deleteKeys = <Key>[];
      if (user.oauthUserId != null) {
        final mappingKey = _db.emptyKey.append(
          OAuthUserID,
          id: user.oauthUserId,
        );
        final mapping = await tx.lookupOrNull<OAuthUserID>(mappingKey);
        if (mapping != null) {
          deleteKeys.add(mappingKey);
        }
      }

      u
        ..oauthUserId = null
        ..created = null
        ..isDeleted = true;
      tx.queueMutations(inserts: [u], deletes: deleteKeys);
      return u;
    });
    await accountBackend.mirrorUserToSql(u);
  }

  /// Removes the package from the Datastore and updates other related
  /// entities. It is safe to call [removePackage] on an already removed
  /// package, as the call is idempotent.
  ///
  /// Creates a [PackageTombstone] row (if not already present) in
  /// SQL representing the removed package. No new package with the same
  /// name can be published.
  Future<
    ({
      int deletedPackages,
      int deletedPackageVersions,
      int deletedPackageVersionInfos,
      int deletedPackageVersionAssets,
      int deletedLikes,
      int deletedAuditLogs,
      int replacedByFixes,
    })
  >
  removePackage(String packageName, {DateTime? moderated}) async {
    final packageKey = _db.emptyKey.append(Package, id: packageName);
    final versions =
        (await _db
                .query<PackageVersion>(ancestorKey: packageKey)
                .run()
                .map((pv) => pv.version!)
                .toList())
            .toSet();

    final pool = Pool(10);
    final futures = <Future>[];
    for (final v in versions) {
      // Deleting public and canonical archives, 404 errors are ignored.
      futures.add(
        pool.withResource(
          () => packageBackend.removePackageTarball(packageName, v),
        ),
      );
    }
    await Future.wait(futures);
    await pool.close();

    _logger.info('Removing package from Package.replacedBy...');
    final replacedByQuery = _db.query<Package>()
      ..filter('replacedBy =', packageName);
    var replacedByFixes = 0;
    await for (final pkg in replacedByQuery.run()) {
      Package? updated;
      await withRetryTransaction(_db, (tx) async {
        final p = await tx.lookupOrNull<Package>(pkg.key);
        if (p == null) {
          return;
        }
        if (p.replacedBy == packageName) {
          p.replacedBy = null;
          p.updated = clock.now().toUtc();
          tx.insert(p);
          updated = p;
        }
        replacedByFixes++;
      });
      if (updated != null) {
        await packageBackend.mirrorPackageToSql(updated!);
      }
    }

    _logger.info('Removing package from PackageVersionInfo ...');
    final deletedPackageVersionInfos = await _db.deleteWithQuery(
      _db.query<PackageVersionInfo>()..filter('package =', packageName),
    );

    _logger.info('Removing package from PackageVersionAsset ...');
    final deletedPackageVersionAssets = await _db.deleteWithQuery(
      _db.query<PackageVersionAsset>()..filter('package =', packageName),
    );
    await packageBackend.deletePackageVersionAssetsFromSql(packageName);

    _logger.info('Removing package from Like ...');
    final deletedLikes = await _db.deleteWithQuery(
      _db.query<Like>()..filter('packageName =', packageName),
    );

    _logger.info('Removing package from AuditLogRecord...');
    final deletedAuditLogRecords = await _db.deleteWithQuery(
      _db.query<AuditLogRecord>()..filter('packages =', packageName),
    );
    await auditBackend.deleteSqlRecordsForPackage(packageName);

    _logger.info('Removing Package from Datastore...');
    var deletedPackages = 0;
    final package = await _db.lookupOrNull<Package>(packageKey);
    if (package == null) {
      // Returning early makes sure we are not creating ghost tombstones
      // because of a typo.
      _logger.info(
        'Package $packageName not found. Removing related elements.',
      );
    } else {
      // Tombstone first: a failure in-between is completed by a repeated call.
      final tombstone = await packageBackend.lookupPackageTombstone(
        packageName,
      );
      if (tombstone == null) {
        final moderatedAt = moderated ?? clock.now().toUtc();
        final uploaders = package.uploaders ?? const <String>[];

        _logger.info('Adding package tombstone ...');
        final stored = await packageBackend.insertPackageTombstone(
          name: packageName,
          moderatedAt: moderatedAt,
          publisherId: package.publisherId,
          uploaders: uploaders,
          versions: [...versions, ...?package.deletedVersions],
          includeSqlVersions: true,
        );
        versions.addAll(stored);
      } else {
        // Completes an interrupted removal: the legacy Datastore copy must
        // exist, otherwise the previous release removes the tombstone.
        await packageBackend.ensureModeratedPackageCopy(packageName);
      }
      await _db.commit(deletes: [packageKey]);
      deletedPackages = 1;
    }

    _logger.info('Removing package from PackageVersion ...');
    await _db.deleteWithQuery(
      _db.query<PackageVersion>(ancestorKey: packageKey),
    );
    await packageBackend.deletePackageFromSql(packageName);

    triggerPackagePostUpdates(packageName);

    _logger.info('Package "$packageName" got successfully removed.');
    return (
      deletedPackages: deletedPackages,
      deletedPackageVersions: versions.length,
      deletedPackageVersionInfos: deletedPackageVersionInfos.deleted,
      deletedPackageVersionAssets: deletedPackageVersionAssets.deleted,
      deletedLikes: deletedLikes.deleted,
      deletedAuditLogs: deletedAuditLogRecords.deleted,
      replacedByFixes: replacedByFixes,
    );
  }

  /// Updates the options (e.g. retraction) of the specific package version and
  /// updates other related entities.
  /// It is safe to call [updateVersionOptions] on an version with the same
  /// options values (e.g. same retracted status), as the call is idempotent.
  Future<void> updateVersionOptions(
    String packageName,
    String version,
    VersionOptions options,
  ) async {
    checkPackageVersionParams(packageName, version);
    InvalidInputException.check(
      options.isRetracted != null,
      'Only updating "isRetracted" is implemented.',
    );
    final caller = await requireAuthenticatedAdmin(
      AdminPermission.manageRetraction,
    );

    if (options.isRetracted != null) {
      final isRetracted = options.isRetracted!;
      _logger.info(
        '${caller.displayId}) initiated the isRetracted status '
        'of package $packageName $version to be $isRetracted.',
      );

      AuditLogRecord? auditLogRecord;
      Package? updatedPackage;
      PackageVersion? updatedVersion;
      await withRetryTransaction(_db, (tx) async {
        final p = await tx.lookupOrNull<Package>(
          _db.emptyKey.append(Package, id: packageName),
        );
        if (p == null) {
          throw NotFoundException.resource(packageName);
        }
        final pv = await tx.lookupOrNull<PackageVersion>(
          p.key.append(PackageVersion, id: version),
        );
        if (pv == null) {
          throw NotFoundException.resource(version);
        }

        if (pv.isRetracted != isRetracted) {
          auditLogRecord = await packageBackend.doUpdateRetractedStatus(
            caller,
            tx,
            p,
            pv,
            isRetracted,
          );
          updatedPackage = p;
          updatedVersion = pv;
        }
      });
      if (auditLogRecord != null) {
        await auditBackend.migrateToSql(auditLogRecord!);
      }
      if (updatedPackage != null) {
        await packageBackend.mirrorPackageToSql(
          updatedPackage!,
          versions: [updatedVersion!],
        );
      }
      triggerPackagePostUpdates(packageName);
    }
  }

  /// Removes the specific package version from the Datastore and updates other
  /// related entities. It is safe to call [removePackageVersion] on an already
  /// removed version, as the call is idempotent.
  @visibleForTesting
  Future<
    ({
      int deletedPackageVersions,
      int deletedPackageVersionInfos,
      int deletedPackageVersionAssets,
    })
  >
  removePackageVersion(String packageName, String version) async {
    var deletedPackageVersions = 0;
    final currentDartSdk = await getCachedDartSdkVersion(
      lastKnownStable: toolStableDartSdkVersion,
    );
    final currentFlutterSdk = await getCachedFlutterSdkVersion(
      lastKnownStable: toolStableFlutterSdkVersion,
    );

    _logger.info('Removing GCS objects ...');
    await packageBackend.removePackageTarball(packageName, version);

    final deletedPackageVersionInfos = await _db.deleteWithQuery(
      _db.query<PackageVersionInfo>()..filter('package =', packageName),
      where: (PackageVersionInfo info) => info.version == version,
    );

    final deletedPackageVersionAssets = await _db.deleteWithQuery(
      _db.query<PackageVersionAsset>()..filter('package =', packageName),
      where: (PackageVersionAsset asset) => asset.version == version,
    );
    await packageBackend.deletePackageVersionAssetsFromSql(
      packageName,
      version: version,
    );

    final updatedPackage = await withRetryTransaction(_db, (tx) async {
      final packageKey = _db.emptyKey.append(Package, id: packageName);
      final package = await tx.lookupOrNull<Package>(packageKey);
      if (package == null) {
        throw Exception('Package "$packageName" does not exists.');
      }

      final versionsQuery = tx.query<PackageVersion>(packageKey);
      final versions = await versionsQuery.run().toList();
      final versionNames = versions.map((v) => v.version).toList();
      if (versionNames.contains(version)) {
        tx.delete(packageKey.append(PackageVersion, id: version));
        deletedPackageVersions = 1;
      } else {
        _logger.info('Package $packageName does not have a version $version.');
      }

      if (versionNames.length == 1 && versionNames.single == version) {
        throw Exception(
          'Last version detected. Use full package removal without the version qualifier.',
        );
      }

      package.updateVersions(
        versions.where((v) => v.version != version).toList(),
        dartSdkVersion: currentDartSdk.semanticVersion,
        flutterSdkVersion: currentFlutterSdk.semanticVersion,
      );
      package.deletedVersions ??= <String>[];
      if (!package.deletedVersions!.contains(version)) {
        package.deletedVersions!.add(version);
      }

      package.updated = clock.now().toUtc();
      tx.insert(package);
      return package;
    });
    await packageBackend.mirrorPackageToSql(
      updatedPackage,
      deletedVersions: [version],
    );

    await purgeScorecardData(packageName, version, isLatest: true);
    triggerPackagePostUpdates(packageName);
    return (
      deletedPackageVersions: deletedPackageVersions,
      deletedPackageVersionInfos: deletedPackageVersionInfos.deleted,
      deletedPackageVersionAssets: deletedPackageVersionAssets.deleted,
    );
  }

  /// Handles `GET '/api/admin/packages/<package>/assigned-tags'`.
  ///
  /// Note, this API end-point is intentionally locked down even if it doesn't
  /// return anything secret. This is because the `/admin/` section is only
  /// intended to be exposed to administrators. Users can read the assigned-tags
  /// through API that returns list of package tags.
  Future<api.AssignedTags> handleGetAssignedTags(String packageName) async {
    checkPackageVersionParams(packageName);
    await requireAuthenticatedAdmin(AdminPermission.manageAssignedTags);
    final package = await packageBackend.lookupPackageRow(packageName);
    if (package == null) {
      throw NotFoundException.resource(packageName);
    }

    return api.AssignedTags(assignedTags: package.assignedTags);
  }

  /// Handles `POST '/api/admin/packages/<package>/assigned-tags'`.
  Future<api.AssignedTags> handlePostAssignedTags(
    String packageName,
    api.PatchAssignedTags body,
  ) async {
    await requireAuthenticatedAdmin(AdminPermission.manageAssignedTags);

    InvalidInputException.check(
      body.assignedTagsAdded.every(
        (tag) => allowedTagPrefixes.any(tag.startsWith),
      ),
      'Only following tag-prefixes are allowed "${allowedTagPrefixes.join("\", ")}"',
    );
    InvalidInputException.check(
      body.assignedTagsAdded
          .toSet()
          .intersection(body.assignedTagsRemoved.toSet())
          .isEmpty,
      'assignedTagsAdded cannot contain tags also removed assignedTagsRemoved',
    );

    Package? updatedPackage;
    final result = await withRetryTransaction(_db, (tx) async {
      final package = await tx.lookupOrNull<Package>(
        _db.emptyKey.append(Package, id: packageName),
      );

      if (package == null) {
        throw NotFoundException.resource(packageName);
      }

      if (package.assignedTags!.any(body.assignedTagsRemoved.contains) ||
          !body.assignedTagsAdded.every(package.assignedTags!.contains)) {
        package.assignedTags!
          ..removeWhere(body.assignedTagsRemoved.contains)
          ..addAll(body.assignedTagsAdded);
        package.updated = clock.now().toUtc();
        tx.insert(package);
        updatedPackage = package;
      }

      return api.AssignedTags(assignedTags: package.assignedTags!);
    });
    if (updatedPackage != null) {
      await packageBackend.mirrorPackageToSql(updatedPackage!);
    }
    return result;
  }

  /// Handles `GET '/api/admin/packages/<package>/uploaders'`.
  ///
  /// Returns the list of uploaders for a package.
  Future<api.PackageUploaders> handleGetPackageUploaders(
    String packageName,
  ) async {
    checkPackageVersionParams(packageName);
    await requireAuthenticatedAdmin(AdminPermission.managePackageOwnership);
    final package = await packageBackend.lookupPackageRow(packageName);
    if (package == null) {
      throw NotFoundException.resource(packageName);
    }
    InvalidInputException.check(
      package.publisherId == null,
      'Package must not be under a publisher.',
    );

    final users = await accountBackend.lookupUsersById(
      await packageBackend.lookupPackageUploaders(packageName),
    );
    return api.PackageUploaders(uploaders: _convertUserRows(users));
  }

  List<api.AdminUserEntry> _convertUserRows(Iterable<UserRow?> users) {
    return users.nonNulls
        .where((u) => !u.isDeleted)
        .map(
          (u) => api.AdminUserEntry(
            userId: u.userId,
            oauthUserId: u.oauthUserId,
            email: u.email,
          ),
        )
        .toList();
  }

  /// Handles `PUT '/api/admin/packages/<package>/uploaders/<email>'`.
  ///
  /// Returns the list of uploaders for a package.
  Future<api.PackageUploaders> handleAddPackageUploader(
    String packageName,
    String email,
  ) async {
    checkPackageVersionParams(packageName);
    final authenticatedAgent = await requireAuthenticatedAdmin(
      AdminPermission.managePackageOwnership,
    );
    if (!await packageBackend.packageExists(packageName)) {
      throw NotFoundException.resource(packageName);
    }

    final uploaderEmail = email.toLowerCase();
    InvalidInputException.check(
      isValidEmail(uploaderEmail),
      'Not a valid email: `$uploaderEmail`.',
    );

    await consentBackend.invitePackageUploader(
      agent: authenticatedAgent,
      packageName: packageName,
      uploaderEmail: uploaderEmail,
    );
    return await handleGetPackageUploaders(packageName);
  }

  /// Handles `DELETE '/api/admin/packages/<package>/uploaders/<email>'`.
  ///
  /// Returns the list of uploaders for a package.
  Future<api.PackageUploaders> handleRemovePackageUploader(
    String packageName,
    String email,
  ) async {
    checkPackageVersionParams(packageName);
    final authenticatedAgent = await requireAuthenticatedAdmin(
      AdminPermission.managePackageOwnership,
    );
    final package = await packageBackend.lookupPackage(packageName);
    if (package == null) {
      throw NotFoundException.resource(packageName);
    }

    final uploaderEmail = email.toLowerCase();
    InvalidInputException.check(
      isValidEmail(uploaderEmail),
      'Not a valid email: `$uploaderEmail`.',
    );
    final uploaderUsers = await accountBackend.lookupUsersByEmail(
      uploaderEmail,
    );
    InvalidInputException.check(
      uploaderUsers.isNotEmpty,
      'No users found for email: `$uploaderEmail`.',
    );

    final auditRecords = <AuditLogRecord>[];
    Package? updatedPackage;
    await withRetryTransaction(_db, (tx) async {
      final p = await tx.lookupValue<Package>(package.key);
      InvalidInputException.check(
        p.publisherId == null,
        'Package must not be under a publisher.',
      );
      var removed = false;
      for (final uploaderUser in uploaderUsers) {
        final r = p.uploaders!.remove(uploaderUser.userId);
        if (r) {
          removed = true;
          final record = await AuditLogRecord.uploaderRemoved(
            agent: authenticatedAgent,
            package: packageName,
            uploaderUserId: uploaderUser.userId,
            uploaderUserEmail: uploaderUser.email,
          );
          auditRecords.add(record);
          tx.insert(record);
        }
      }
      if (removed) {
        if (p.uploaders!.isEmpty) {
          p.isDiscontinued = true;
          final record = await AuditLogRecord.packageOptionsUpdated(
            agent: authenticatedAgent,
            package: packageName,
            publisherId: p.publisherId,
            options: ['discontinued'],
          );
          auditRecords.add(record);
          tx.insert(record);
        }
        p.updated = clock.now().toUtc();
        tx.insert(p);
        updatedPackage = p;
      }
    });
    for (final record in auditRecords) {
      await auditBackend.migrateToSql(record);
    }
    if (updatedPackage != null) {
      await packageBackend.mirrorPackageToSql(updatedPackage!);
    }
    return await handleGetPackageUploaders(packageName);
  }

  Future<api.AdminListActionsResponse> listActions() async {
    await requireAuthenticatedAdmin(AdminPermission.invokeAction);

    return api.AdminListActionsResponse(
      actions: AdminAction.actions
          .map(
            (action) => api.AdminAction(
              name: action.name,
              summary: action.summary,
              description: action.description,
              options: action.options,
            ),
          )
          .toList(),
    );
  }

  Future<api.AdminInvokeActionResponse> invokeAction(
    String actionName,
    Map<String, String> args,
  ) async {
    final caller = await requireAuthenticatedAdmin(
      AdminPermission.invokeAction,
    );

    final action = AdminAction.actions.firstWhereOrNull(
      (a) => a.name == actionName,
    );
    if (action == null) {
      throw NotFoundException.resource(actionName);
    }

    // Don't allow unknown arguments
    final unknownArgs = args.keys.toSet().difference(
      action.options.keys.toSet(),
    );
    InvalidInputException.check(
      unknownArgs.isEmpty,
      'Unknown options: ${unknownArgs.join(',')}',
    );

    Map<String, Object?> redact(Map<String, Object?> map) => {
      for (final MapEntry(:key, :value) in map.entries)
        key: (key == 'access-token' || key == 'cookie') && value != null
            ? '<redacted>'
            : value,
    };

    final sw = Stopwatch()..start();
    _logger.info(
      'Admin ${caller.displayId} invoking action "$actionName" '
      'with args: ${json.encode(redact(args))}',
    );
    try {
      final result = await action.invoke({
        for (final k in action.options.keys) k: args[k],
      });
      _logger.info(
        'Admin ${caller.displayId} invoked action "$actionName" '
        'in ${sw.elapsed} with output: ${json.encode(redact(result))}',
      );
      return api.AdminInvokeActionResponse(output: result);
    } catch (e, st) {
      _logger.warning(
        'Admin ${caller.displayId} failed invoking action "$actionName" '
        'after ${sw.elapsed}',
        e,
        st,
      );
      rethrow;
    }
  }

  /// The Datastore key of the [ModerationCase] with [caseId].
  Key moderationCaseKey(String caseId) =>
      dbService.emptyKey.append(ModerationCase, id: caseId);

  /// Looks up the [ModerationCase] entity in Datastore.
  ///
  /// Use [lookupModerationCaseRow] for reading the case from SQL.
  @visibleForTesting
  Future<ModerationCase?> lookupModerationCase(String caseId) async {
    return await dbService.lookupOrNull<ModerationCase>(
      moderationCaseKey(caseId),
    );
  }

  /// Reads the case with [caseId] from SQL.
  ///
  /// Returns `null` if the case doesn't exist.
  Future<ModerationCaseRow?> lookupModerationCaseRow(String caseId) async {
    return await primaryDatabase.withRetry(
      (db) => db.moderationCases.byKey(caseId).fetch(),
    );
  }

  /// Creates a new case in SQL (and then mirrors it to Datastore).
  Future<ModerationCaseRow> createModerationCase({
    required String caseId,
    required String reporterEmail,
    required String source,
    required String kind,
    required String status,
    required String subject,
    required bool isSubjectOwner,
    required String? url,
    required String? appealedCaseId,
    DateTime? openedAt,
  }) async {
    final row = await primaryDatabase.transactWithRetry(
      (db) => db.moderationCases
          .insertValue(
            caseId: caseId,
            reporterEmail: reporterEmail,
            openedAt: openedAt ?? clock.now().toUtc(),
            source: source,
            kind: kind,
            subject: subject,
            url: url,
            appealedCaseId: appealedCaseId,
            isSubjectOwner: isSubjectOwner,
            status: status,
          )
          .returnInserted()
          .executeAndFetch(),
    );
    await _tryMirrorModerationCaseToDatastore(caseId);
    return row;
  }

  /// Updates the selected fields of the case in SQL (and then mirrors it to
  /// Datastore).
  Future<ModerationCaseRow> updateModerationCase(
    String caseId, {
    String? kind,
    String? reporterEmail,
    String? source,
    String? status,
  }) async {
    final row = await primaryDatabase.transactWithRetry((db) async {
      final mc = await db.moderationCases.byKey(caseId).fetch();
      if (mc == null) {
        throw NotFoundException.resource(caseId);
      }
      final newStatus = status ?? mc.status;
      InvalidInputException.check(
        (mc.resolvedAt != null && newStatus != ModerationStatus.pending) ||
            (mc.resolvedAt == null && newStatus == ModerationStatus.pending),
        'resolved timestamp in conflict with status',
      );
      return await db.moderationCases
          .byKey(caseId)
          .update(
            (_, set) => set(
              kind: (kind ?? mc.kind).asExpr,
              reporterEmail: (reporterEmail ?? mc.reporterEmail).asExpr,
              source: (source ?? mc.source).asExpr,
              status: newStatus.asExpr,
            ),
          )
          .returnUpdated()
          .executeAndFetch();
    });
    await _tryMirrorModerationCaseToDatastore(caseId);
    return row!;
  }

  /// Resolves the pending case in SQL (and then mirrors it to Datastore).
  ///
  /// When [status] is `null`, it is derived from the case kind and the action
  /// logs of the case (and of the appealed case).
  Future<ModerationCaseRow> resolveModerationCase(
    String caseId, {
    required String? status,
    required String grounds,
    required String violation,
    required String? reason,
  }) async {
    final row = await primaryDatabase.transactWithRetry((db) async {
      final mc = await db.moderationCases.byKey(caseId).fetch();
      if (mc == null) {
        throw NotFoundException.resource(caseId);
      }
      if (mc.status != ModerationStatus.pending) {
        throw InvalidInputException('ModerationCase is already closed.');
      }

      Future<bool> hasActionLog(String id) async {
        final logs = await db.moderationActionLogs
            .where((l) => l.caseId.equalsValue(id))
            .select((l) => (l.logId,))
            .fetch();
        return logs.isNotEmpty;
      }

      final hasModeratedAction = await hasActionLog(caseId);

      var newStatus = status;
      if (newStatus == null) {
        if (mc.kind == ModerationKind.notification) {
          newStatus = hasModeratedAction
              ? ModerationStatus.moderationApplied
              : ModerationStatus.noAction;
        } else if (mc.kind == ModerationKind.appeal) {
          final appealedCaseId = mc.appealedCaseId!;
          if (await db.moderationCases.byKey(appealedCaseId).fetch() == null) {
            throw NotFoundException.resource(appealedCaseId);
          }
          final appealHadModeratedAction = await hasActionLog(appealedCaseId);
          if (appealHadModeratedAction) {
            newStatus = hasModeratedAction
                ? ModerationStatus.moderationReverted
                : ModerationStatus.moderationUpheld;
          } else {
            newStatus = hasModeratedAction
                ? ModerationStatus.noActionReverted
                : ModerationStatus.noActionUpheld;
          }
        } else {
          throw UnimplementedError('Kind "${mc.kind}" is not implemented.');
        }
      }

      if (ModerationStatus.wasModerationApplied(newStatus)) {
        InvalidInputException.checkAnyOf(
          grounds,
          'grounds',
          ModerationGrounds.resolveValues,
        );
        InvalidInputException.checkAnyOf(
          violation,
          'violation',
          ModerationViolation.violationValues,
        );
        InvalidInputException.checkNotNull(reason, 'reason');
        InvalidInputException.checkStringLength(reason, 'reason', minimum: 10);
      } else {
        InvalidInputException.check(
          grounds == ModerationGrounds.none,
          '"grounds" must be `none`',
        );
        InvalidInputException.check(
          violation == ModerationViolation.none,
          '"violation" must be `none`',
        );
        InvalidInputException.checkNull(reason, 'reason');
      }

      return await db.moderationCases
          .byKey(caseId)
          .update(
            (_, set) => set(
              resolvedAt: clock.now().toUtc().asExpr,
              status: newStatus!.asExpr,
              grounds: grounds.asExpr,
              violation: violation.asExpr,
              reason: reason.asExpr,
            ),
          )
          .returnUpdated()
          .executeAndFetch();
    });
    await _tryMirrorModerationCaseToDatastore(caseId);
    return row!;
  }

  /// Appends an entry to the action log of the case in SQL (and then mirrors
  /// the case to Datastore).
  ///
  /// The append is idempotent: if the latest entry of the [subject] already
  /// has the same [action] and [note], nothing is added (e.g. when an action
  /// is re-run after a partial failure).
  Future<void> appendModerationActionLog(
    String caseId,
    String subject,
    ModerationAction action,
    String? note,
  ) async {
    final now = clock.now().toUtc();
    await primaryDatabase.transactWithRetry((db) async {
      if (await db.moderationCases.byKey(caseId).fetch() == null) {
        throw NotFoundException.resource(caseId);
      }
      final subjectLogs = await db.moderationActionLogs
          .where(
            (l) =>
                l.caseId.equalsValue(caseId) & l.subject.equalsValue(subject),
          )
          .orderBy((l) => [(l.logId, Order.ascending)])
          .fetch();
      final last = subjectLogs.lastOrNull;
      if (last != null && last.action == action.name && last.note == note) {
        return;
      }
      await db.moderationActionLogs
          .insertValue(
            caseId: caseId,
            logId: _ulidFactory
                .next(millis: now.millisecondsSinceEpoch)
                .toUuid(),
            createdAt: now,
            subject: subject,
            action: action.name,
            note: note,
          )
          .execute();
    });
    await _tryMirrorModerationCaseToDatastore(caseId);
  }

  /// Deletes the case (and its action log) from SQL and from Datastore.
  ///
  /// Throws [NotFoundException] if the case doesn't exist.
  Future<void> deleteModerationCase(String caseId) async {
    final deleted = await primaryDatabase.transactWithRetry((db) async {
      final row = await db.moderationCases.byKey(caseId).fetch();
      if (row == null) return false;
      await db.moderationCases.byKey(caseId).delete().execute();
      return true;
    });
    if (!deleted) {
      throw NotFoundException.resource(caseId);
    }
    await _tryMirrorModerationCaseToDatastore(caseId);
  }

  /// Fetches the [ModerationCaseRow]s (optionally narrowed by [where]) together
  /// with their action log entries. The cases are ordered by [orderBy]
  /// (if specified), then by `caseId`.
  ///
  /// The action logs of each case are sorted by `logId`.
  Future<List<(ModerationCaseRow, List<ModerationActionLog>)>>
  fetchModerationCasesWithLogs({
    Expr<bool?> Function(Expr<ModerationCaseRow> c)? where,
    List<(Expr<Comparable<dynamic>?>, Order)> Function(
      Expr<ModerationCaseRow> c,
    )?
    orderBy,
  }) async {
    final rows = await primaryDatabase.withRetry((db) {
      final cases = where == null
          ? db.moderationCases
          : db.moderationCases.where(where);
      return cases
          .leftJoin(db.moderationActionLogs)
          .on((c, l) => c.caseId.equals(l.caseId))
          .orderBy(
            (c, l) => [
              if (orderBy != null) ...orderBy(c),
              (c.caseId, Order.ascending),
              (l.logId, Order.ascending),
            ],
          )
          .fetch();
    });
    final cases = <String, ModerationCaseRow>{};
    final logs = <String, List<ModerationActionLog>>{};
    for (final (c, l) in rows) {
      cases[c.caseId] = c;
      final list = logs.putIfAbsent(c.caseId, () => []);
      if (l != null) {
        list.add(l);
      }
    }
    return [for (final c in cases.values) (c, logs[c.caseId]!)];
  }

  /// Fetches the action log entries of the case with [caseId],
  /// in logId (chronological) order.
  Future<List<ModerationActionLog>> fetchModerationActionLogs(
    String caseId,
  ) async {
    return await primaryDatabase.withRetry(
      (db) => db.moderationActionLogs
          .where((l) => l.caseId.equalsValue(caseId))
          .orderBy((l) => [(l.logId, Order.ascending)])
          .fetch(),
    );
  }

  static bool _isSameActionLog(
    ModerationActionLog l,
    ModerationActionLogEntry e,
  ) =>
      l.createdAt.isAtSameMomentAs(e.timestamp) &&
      l.subject == e.subject &&
      l.action == e.moderationAction.name &&
      l.note == e.note;

  static bool _isSameMomentOrBothNull(DateTime? a, DateTime? b) =>
      a == null ? b == null : (b != null && a.isAtSameMomentAs(b));

  /// Makes the Datastore [ModerationCase] entity match the SQL rows of the
  /// case (the entity is deleted if the SQL row is missing).
  ///
  /// SQL is the primary source, the Datastore entity is only a copy.
  /// Returns whether the Datastore entity was changed.
  Future<bool> mirrorModerationCaseToDatastore(String caseId) async {
    final row = await lookupModerationCaseRow(caseId);
    final logs = row == null
        ? const <ModerationActionLog>[]
        : await fetchModerationActionLogs(caseId);
    final key = moderationCaseKey(caseId);
    return await withRetryTransaction(_db, (tx) async {
      final mc = await tx.lookupOrNull<ModerationCase>(key);
      if (row == null) {
        if (mc == null) return false;
        tx.delete(key);
        return true;
      }
      final actionLog = models.ModerationActionLog(
        entries: [
          for (final l in logs)
            ModerationActionLogEntry(
              timestamp: l.createdAt,
              subject: l.subject,
              moderationAction: ModerationAction.values.byName(l.action),
              note: l.note,
            ),
        ],
      );
      if (mc != null && _isModerationCaseEntitySame(mc, row, logs)) {
        return false;
      }
      final entity = mc ?? (ModerationCase()..id = caseId);
      entity
        ..reporterEmail = row.reporterEmail
        ..opened = row.openedAt
        ..resolved = row.resolvedAt
        ..source = row.source
        ..kind = row.kind
        ..subject = row.subject
        ..url = row.url
        ..appealedCaseId = row.appealedCaseId
        ..isSubjectOwner = row.isSubjectOwner
        ..status = row.status
        ..grounds = row.grounds
        ..violation = row.violation
        ..reason = row.reason
        ..setActionLog(actionLog);
      tx.insert(entity);
      return true;
    });
  }

  static bool _isModerationCaseEntitySame(
    ModerationCase mc,
    ModerationCaseRow row,
    List<ModerationActionLog> logs,
  ) {
    if (mc.reporterEmail != row.reporterEmail ||
        !mc.opened.isAtSameMomentAs(row.openedAt) ||
        !_isSameMomentOrBothNull(mc.resolved, row.resolvedAt) ||
        mc.source != row.source ||
        mc.kind != row.kind ||
        mc.subject != row.subject ||
        mc.url != row.url ||
        mc.appealedCaseId != row.appealedCaseId ||
        mc.isSubjectOwner != row.isSubjectOwner ||
        mc.status != row.status ||
        mc.grounds != row.grounds ||
        mc.violation != row.violation ||
        mc.reason != row.reason) {
      return false;
    }
    final entries = mc.getActionLog().entries;
    if (entries.length != logs.length) return false;
    for (var i = 0; i < logs.length; i++) {
      if (!_isSameActionLog(logs[i], entries[i])) return false;
    }
    return true;
  }

  /// Writes the Datastore copy of the case, logging failures (see
  /// [backfillModerationCasesDatastoreFromSql]).
  Future<void> _tryMirrorModerationCaseToDatastore(String caseId) async {
    try {
      await mirrorModerationCaseToDatastore(caseId);
    } catch (e, st) {
      _logger.severe(
        'Failed to update the Datastore copy of ModerationCase "$caseId".',
        e,
        st,
      );
    }
  }

  /// Syncs the Datastore [ModerationCase] entities with SQL: writes the
  /// missing or changed entities.
  ///
  /// Entities without a SQL row are only logged and never deleted, as they
  /// may have been written by an instance that doesn't use SQL yet.
  ///
  /// Returns the number of cases that were changed in Datastore.
  Future<int> backfillModerationCasesDatastoreFromSql() async {
    var count = 0;
    final caseIds = (await primaryDatabase.withRetry(
      (db) => db.moderationCases.select((c) => (c.caseId,)).fetch(),
    )).toSet();
    final entityIds = <String>{};
    await for (final mc in _db.query<ModerationCase>().run()) {
      entityIds.add(mc.caseId);
    }
    for (final caseId in caseIds) {
      if (await mirrorModerationCaseToDatastore(caseId)) count++;
    }
    for (final caseId in entityIds.difference(caseIds)) {
      _logger.warning(
        'ModerationCase "$caseId" has no SQL row, keeping the Datastore entity.',
      );
    }
    return count;
  }

  /// Returns a valid [ModerationCaseRow] if it exists.
  /// Returns `null` if [caseId] is `none`.
  ///
  /// Throws exceptions otherwise.
  Future<ModerationCaseRow?> loadAndVerifyModerationCaseForAdminAction(
    String? caseId,
  ) async {
    InvalidInputException.check(
      caseId != null && caseId.isNotEmpty,
      'case must be given',
    );
    if (caseId == 'none') {
      return null;
    }

    final refCase = await lookupModerationCaseRow(caseId!);
    if (refCase == null) {
      throw NotFoundException.resource(caseId);
    }
    return refCase;
  }

  /// Scans SQL and deletes [ModerationCase] entries opened more than 3 years ago.
  Future<void> deleteModerationCases() async {
    final before = clock.ago(days: 3 * 365).toUtc();

    /// Querying the cases that were opened before the threshold,
    /// as the resolved timestamp may be null for ongoing cases.
    final caseIds = await primaryDatabase.withRetry(
      (db) => db.moderationCases
          .where((c) => c.openedAt < before.asExpr)
          .orderBy((c) => [(c.openedAt, Order.ascending)])
          .select((c) => (c.caseId,))
          .fetch(),
    );
    for (final caseId in caseIds) {
      _logger.info('Deleting ModerationCase: $caseId');
      try {
        await deleteModerationCase(caseId);
      } on NotFoundException {
        // deleted concurrently
      }
      _logger.info('Deleted ModerationCase: $caseId');
    }
  }

  /// Scans datastore and deletes moderated subjects where the last action
  /// was more than 3 years ago.
  Future<void> deleteModeratedSubjects() async {
    final before = clock.ago(days: 3 * 366).toUtc(); // extra buffer days
    // delete packages
    final packages = await primaryDatabase.withRetry(
      (db) => db.packages
          .where(
            (p) => p.isModerated & (p.moderatedAt.asNotNull() < toExpr(before)),
          )
          .orderBy((p) => [(p.moderatedAt, Order.ascending)])
          .select((p) => (p.name,))
          .fetch(),
    );
    for (final name in packages) {
      // sanity check: the SQL data may be stale
      final current = await packageBackend.lookupPackage(name);
      if (current == null ||
          !current.isModerated ||
          current.moderatedAt == null ||
          !current.moderatedAt!.isBefore(before)) {
        continue;
      }
      _logger.info('Deleting moderated package: $name');
      await removePackage(name, moderated: current.moderatedAt);
      _logger.info('Deleted moderated package: $name');
    }

    // delete package versions
    final versions = await primaryDatabase.withRetry(
      (db) => db.packageVersions
          .where(
            (v) => v.isModerated & (v.moderatedAt.asNotNull() < toExpr(before)),
          )
          .orderBy((v) => [(v.moderatedAt, Order.ascending)])
          .select((v) => (v.package, v.version))
          .fetch(),
    );
    for (final (package, version) in versions) {
      // sanity check: the SQL data may be stale
      final current = await _db.lookupOrNull<PackageVersion>(
        _db.emptyKey
            .append(Package, id: package)
            .append(PackageVersion, id: version),
      );
      if (current == null ||
          !current.isModerated ||
          current.moderatedAt == null ||
          !current.moderatedAt!.isBefore(before)) {
        continue;
      }
      final key = QualifiedVersionKey(package: package, version: version);
      _logger.info('Deleting moderated package version: $key');
      await removePackageVersion(package, version);
      _logger.info('Deleted moderated package version: $key');
    }

    // delete publishers
    final publisherQuery = _db.query<Publisher>()
      ..filter('moderatedAt <', before)
      ..order('moderatedAt');
    await for (final publisher in publisherQuery.run()) {
      // sanity check
      if (!publisher.isModerated) {
        continue;
      }

      _logger.info('Deleting moderated publisher: ${publisher.publisherId}');

      // removes packages of this publisher, no uploaders will be set, marks discontinued
      final pkgQuery = _db.query<Package>()
        ..filter('publisherId =', publisher.publisherId);
      await for (final pkg in pkgQuery.run()) {
        final updated = await withRetryTransaction(_db, (tx) async {
          final p = await tx.lookupOrNull<Package>(pkg.key);
          if (p == null) return null;
          if (p.publisherId != publisher.publisherId) return null;

          p.publisherId = null;
          p.updated = clock.now().toUtc();
          p.isDiscontinued = true;
          tx.insert(p);
          return p;
        });
        if (updated != null) {
          await packageBackend.mirrorPackageToSql(updated);
        }
      }

      // removes publisher members
      await _db.deleteWithQuery(
        _db.query<PublisherMember>(ancestorKey: publisher.key),
      );

      // removes publisher entity
      await withRetryTransaction(_db, (tx) async => tx.delete(publisher.key));
      await publisherBackend.mirrorPublisherToSql(publisher.publisherId);

      _logger.info('Deleted moderated publisher: ${publisher.publisherId}');
    }

    // mark user instances deleted
    final moderatedUsers = await primaryDatabase.withRetry(
      (db) => db.users
          .where(
            (u) =>
                u.isModerated &
                u.isDeleted.not() &
                (u.moderatedAt.asNotNull() < before.asExpr),
          )
          .orderBy((u) => [(u.moderatedAt, Order.ascending)])
          .fetch(),
    );
    for (final u in moderatedUsers) {
      final user = await accountBackend.lookupUserById(u.userId);
      // re-check, the user may have been un-moderated or deleted meanwhile
      if (user == null || !user.isModerated || user.isDeleted) {
        continue;
      }

      _logger.info('Deleting moderated user: ${user.userId}');
      await _removeUser(user);
      _logger.info('Deleting moderated user: ${user.userId}');
    }
  }

  /// Scans datastore and deletes admin-deleted entities where the last action
  /// was more than 2 months ago.
  Future<void> deleteAdminDeletedEntities() async {
    final before = clock.ago(days: 62).toUtc(); // extra buffer days

    // delete packages
    final packages = await primaryDatabase.withRetry(
      (db) => db.packages
          .where(
            (p) =>
                p.isAdminDeleted &
                (p.adminDeletedAt.asNotNull() < toExpr(before)),
          )
          .orderBy((p) => [(p.adminDeletedAt, Order.ascending)])
          .select((p) => (p.name,))
          .fetch(),
    );
    for (final name in packages) {
      // sanity check: the SQL data may be stale
      final current = await packageBackend.lookupPackage(name);
      if (current == null ||
          !current.isAdminDeleted ||
          current.adminDeletedAt == null ||
          !current.adminDeletedAt!.isBefore(before)) {
        continue;
      }
      _logger.info('Deleting admin-deleted package: $name');
      await removePackage(name);
      _logger.info('Deleted admin-deleted package: $name');
    }

    // delete package versions
    final versions = await primaryDatabase.withRetry(
      (db) => db.packageVersions
          .where(
            (v) =>
                v.isAdminDeleted &
                (v.adminDeletedAt.asNotNull() < toExpr(before)),
          )
          .orderBy((v) => [(v.adminDeletedAt, Order.ascending)])
          .select((v) => (v.package, v.version))
          .fetch(),
    );
    for (final (package, version) in versions) {
      // sanity check: the SQL data may be stale
      final current = await _db.lookupOrNull<PackageVersion>(
        _db.emptyKey
            .append(Package, id: package)
            .append(PackageVersion, id: version),
      );
      if (current == null ||
          !current.isAdminDeleted ||
          current.adminDeletedAt == null ||
          !current.adminDeletedAt!.isBefore(before)) {
        continue;
      }
      final key = QualifiedVersionKey(package: package, version: version);
      _logger.info('Deleting admin-deleted package version: $key');
      await removePackageVersion(package, version);
      _logger.info('Deleted admin-deleted package version: $key');
    }
  }

  /// Whether the [ModerationCase] has been appealed by [email] already.
  Future<bool> isModerationCaseAppealedByEmail({
    required String caseId,
    required String email,
  }) async {
    final rows = await primaryDatabase.withRetry(
      (db) => db.moderationCases
          .where((c) => c.appealedCaseId.equalsValue(caseId))
          .where((c) => c.reporterEmail.equalsValue(email))
          .select((c) => (c.caseId,))
          .fetch(),
    );
    return rows.isNotEmpty;
  }
}
