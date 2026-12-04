// Copyright (c) 2014, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:_pub_shared/data/account_api.dart' as account_api;
import 'package:_pub_shared/data/package_api.dart' as api;
import 'package:_pub_shared/utils/sdk_version_cache.dart';
import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:convert/convert.dart';
import 'package:crypto/crypto.dart';
import 'package:gcloud/service_scope.dart' as ss;
import 'package:gcloud/storage.dart';
import 'package:logging/logging.dart';
import 'package:meta/meta.dart';
import 'package:pool/pool.dart';
import 'package:pub_dev/database/database.dart';
import 'package:pub_dev/database/schema.dart';
import 'package:pub_dev/package/api_export/api_exporter.dart';
import 'package:pub_dev/package/api_export/exported_api.dart';
import 'package:pub_dev/scorecard/backend.dart';
import 'package:pub_dev/service/async_queue/async_queue.dart';
import 'package:pub_dev/service/rate_limit/rate_limit.dart';
import 'package:pub_dev/shared/changelog.dart';
import 'package:pub_dev/shared/monitoring.dart';
import 'package:pub_dev/shared/versions.dart';
import 'package:pub_dev/task/backend.dart';
import 'package:pub_package_reader/pub_package_reader.dart';
import 'package:pub_semver/pub_semver.dart';
import 'package:pubspec_parse/pubspec_parse.dart' as pubspec_parse;
import 'package:typed_sql/typed_sql.dart';

import '../account/agent.dart';
import '../account/backend.dart';
import '../account/consent_backend.dart';
import '../audit/backend.dart';
import '../audit/models.dart';
import '../publisher/backend.dart';
import '../service/email/backend.dart';
import '../service/email/email_templates.dart';
import '../service/email/models.dart';
import '../service/secret/backend.dart';
import '../shared/configuration.dart';
import '../shared/datastore.dart';
import '../shared/env_config.dart';
import '../shared/exceptions.dart';
import '../shared/redis_cache.dart' show cache, EntryPurgeExt;
import '../shared/storage.dart';
import '../shared/urls.dart' as urls;
import '../shared/utils.dart';
import 'attestation_verifier.dart';
import 'model_properties.dart';
import 'models.dart';
import 'name_tracker.dart';
import 'overrides.dart';
import 'upload_signer_service.dart';

// The maximum stored length of `README.md` and other user-provided file content
// that is stored separately in the database.
final maxAssetContentLength = 256 * 1024;

// The maximum length of an attestation bundle.
//
// Note: unlike the assets extracted from an archive, attestations are rejected
//       (rather than truncated) when they are longer than this, as a truncated
//       attestation could never be verified.
final maxAttestationContentLength = 128 * 1024;

/// The `Content-Type` of an attestation bundle, as stored and as served.
const attestationContentType = 'application/json; charset="utf-8"';

/// The maximum number of versions a package is allowed to have.
final _defaultMaxVersionsPerPackage = 1000;

final Logger _logger = Logger('pub.cloud_repository');

/// Matches the UUIDs created by `createUuid()`, used to identify uploads.
final _uuidRegExp = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
  caseSensitive: false,
);
final _validGitHubUserOrRepoRegExp = RegExp(
  r'^[a-z0-9\-\._]+$',
  caseSensitive: false,
);
// NOTE: The `/` character is allowed inside the tag pattern because we are
//       not splitting the `refs/tags/` prefix. A change of that parsing
//       should specifically test the presence of `/`.
final _validGitHubVersionPattern = RegExp(
  r'^[a-z0-9\-._/]+$',
  caseSensitive: false,
);
final _validGitHubEnvironment = RegExp(
  r'^[a-z0-9\-\._]+$',
  caseSensitive: false,
);

/// Sets the package backend service.
void registerPackageBackend(PackageBackend backend) =>
    ss.register(#_packageBackend, backend);

/// The active package backend service.
PackageBackend get packageBackend =>
    ss.lookup(#_packageBackend) as PackageBackend;

/// Represents the backend for the pub site.
class PackageBackend {
  final DatastoreDB db;

  final Storage _storage;

  /// The Cloud Storage bucket to use for incoming package archives.
  /// The following files are present:
  /// - `tmp/$guid` (incoming package archive that was uploaded, but not yet processed)
  final Bucket _incomingBucket;

  /// The Cloud Storage bucket to use for canonical package archives.
  final Bucket _canonicalBucket;

  /// The Cloud Storage bucket to use for exported API responses (including public tarballs).
  final Bucket _exportedApiBucket;

  @visibleForTesting
  int maxVersionsPerPackage = _defaultMaxVersionsPerPackage;

  PackageBackend(
    this.db,
    this._storage,
    this._incomingBucket,
    this._canonicalBucket,
    this._exportedApiBucket,
  );

  /// Whether the package exists and is not blocked or deleted.
  Future<bool> isPackageVisible(String package) async {
    return (await cache.packageVisible(package).get(() async {
      final row = await lookupPackageRow(package);
      return row != null && row.isVisible;
    }))!;
  }

  Stream<PackageRow> allPackages({int batchSize = 100}) {
    return fetchAllPaginated<PackageRow, String>(
      initialCursor: '',
      batchSize: batchSize,
      fetchPage: (db, after, batchSize) => db.packages
          .where((p) => p.name.greaterThanValue(after))
          .orderBy((p) => [(p.name, Order.ascending)])
          .limit(batchSize)
          .fetch(),
      cursorOf: (row) => row.name,
    );
  }

  /// Lists the package names with their latest stable version, without
  /// loading the full rows.
  Stream<({String name, String latestVersion})> allPackageLatestVersions() {
    return fetchAllPaginated<({String name, String latestVersion}), String>(
      initialCursor: '',
      batchSize: 1000,
      fetchPage: (db, after, batchSize) async {
        final rows = await db.packages
            .where((p) => p.name.greaterThanValue(after))
            .orderBy((p) => [(p.name, Order.ascending)])
            .limit(batchSize)
            .select((p) => (p.name, p.latestVersion))
            .fetch();
        return [for (final (n, v) in rows) (name: n, latestVersion: v)];
      },
      cursorOf: (r) => r.name,
    );
  }

  Stream<String> allPackageNames() {
    return fetchAllPaginated<String, String>(
      initialCursor: '',
      batchSize: 1000,
      fetchPage: (db, after, batchSize) => db.packages
          .where((p) => p.name.greaterThanValue(after))
          .orderBy((p) => [(p.name, Order.ascending)])
          .limit(batchSize)
          .select((p) => (p.name,))
          .fetch(),
      cursorOf: (name) => name,
    );
  }

  /// Packages updated after [since], latest first.
  Stream<({String name, DateTime updated})> listPackagesUpdatedSince(
    DateTime since, {
    int batchSize = 1000,
  }) {
    // Keyset pagination on (updatedAt desc, name asc).
    return fetchAllPaginated<
      ({String name, DateTime updated}),
      ({DateTime updated, String name})
    >(
      initialCursor: (updated: DateTime.utc(9999), name: ''),
      batchSize: batchSize,
      fetchPage: (db, after, batchSize) async {
        final rows = await db.packages
            .where(
              (p) =>
                  (p.updatedAt > toExpr(since)) &
                  (p.updatedAt <= toExpr(after.updated)) &
                  ((p.updatedAt < toExpr(after.updated)) |
                      (p.name > toExpr(after.name))),
            )
            .orderBy(
              (p) => [
                (p.updatedAt, Order.descending),
                (p.name, Order.ascending),
              ],
            )
            .limit(batchSize)
            .select((p) => (p.name, p.updatedAt))
            .fetch();
        return [for (final (n, u) in rows) (name: n, updated: u)];
      },
      cursorOf: (r) => (updated: r.updated, name: r.name),
    );
  }

  /// Returns the names of the packages owned by [publisherId].
  Future<List<String>> packageNamesOfPublisher(String publisherId) async {
    final rows = await primaryDatabase.withRetry(
      (db) => db.packages
          .where((p) => p.publisherId.equalsValue(publisherId))
          .orderBy((p) => [(p.name, Order.ascending)])
          .select((p) => (p.name,))
          .fetch(),
    );
    return rows;
  }

  /// Datastore listing, for backfills only.
  Stream<Package> datastoreAllPackages() => db.query<Package>().run();

  Stream<String> datastoreAllPackageNames() {
    return datastoreAllPackages().map((p) => p.name!);
  }

  /// Retrieves the packages that need to be included in sitemap.txt.
  Stream<PackageRow> sitemapPackageNames() async* {
    final rows = await primaryDatabase.withRetry(
      (db) => db.packages
          .where(
            (p) => p.updatedAt.isAfterValue(
              clock.now().toUtc().subtract(robotsVisibilityMaxAge),
            ),
          )
          .fetch(),
    );
    yield* Stream.fromIterable(
      rows
          .where((p) => p.isIncludedInRobots)
          .where((p) => !isSdkPackage(p.name)),
    );
  }

  /// Retrieves package versions ordered by their published date descending.
  Future<List<PackageVersionRow>> latestPackageVersions({
    int offset = 0,
    required int limit,
  }) async {
    final versions = await primaryDatabase.withRetry(
      (db) => db.packageVersions
          .orderBy(
            (v) => [
              (v.createdAt, Order.descending),
              (v.version, Order.descending),
              (v.package, Order.descending),
            ],
          )
          .limit(limit)
          .offset(offset)
          .fetch(),
    );
    final results = <PackageVersionRow>[];
    for (final v in versions) {
      if (isSdkPackage(v.package)) continue;
      if (!(await isPackageVisible(v.package))) continue;
      results.add(v);
    }
    return results;
  }

  /// Returns the latest stable version of a package.
  Future<String?> getLatestVersion(String package) async {
    return cache.packageLatestVersion(package).get(() async {
      final latest = await primaryDatabase.withRetry(
        (db) => db.packages
            .byKey(package)
            .select((p) => (p.latestVersion,))
            .fetch(),
      );
      return latest;
    });
  }

  /// Looks up a package by name.
  ///
  /// Returns `null` if the package doesn't exist.
  Future<Package?> lookupPackage(String packageName) async {
    final packageKey = db.emptyKey.append(Package, id: packageName);
    return await db.lookupOrNull<Package>(packageKey);
  }

  /// Whether the package exists in SQL.
  Future<bool> packageExists(String packageName) async {
    return await primaryDatabase.withRetry(
          (db) =>
              db.packages.byKey(packageName).select((p) => (p.name,)).fetch(),
        ) !=
        null;
  }

  /// Looks up a package by name from SQL.
  ///
  /// Returns `null` if the package doesn't exist.
  Future<PackageRow?> lookupPackageRow(String packageName) async {
    return await primaryDatabase.withRetry(
      (db) => db.packages.byKey(packageName).fetch(),
    );
  }

  /// Returns the `User.userId` list of the uploaders of the [packageName]
  /// from SQL, in a stable order.
  Future<List<String>> lookupPackageUploaders(String packageName) async {
    return await primaryDatabase.withRetry(
      (db) => db.packageUploaders
          .where((u) => u.package.equalsValue(packageName))
          .orderBy((u) => [(u.userId, Order.ascending)])
          .select((u) => (u.userId,))
          .fetch(),
    );
  }

  /// Returns the number of likes of the [packageName] from SQL, or `null` if
  /// the package is not present in SQL.
  Future<int?> lookupLikesCount(String packageName) async {
    return await primaryDatabase.withRetry(
      (db) =>
          db.packages.byKey(packageName).select((p) => (p.likesCount,)).fetch(),
    );
  }

  /// Looks up the [PackageTombstone] of a removed (moderated) package in SQL.
  ///
  /// Returns `null` if the package has no tombstone.
  Future<PackageTombstone?> lookupPackageTombstone(String packageName) async {
    return await primaryDatabase.withRetry(
      (db) => db.packageTombstones.byKey(packageName).fetch(),
    );
  }

  /// Looks up a reserved package by name.
  ///
  /// Returns `null` if the package doesn't exist.
  Future<ReservedPackage?> lookupReservedPackage(String packageName) async {
    return await primaryDatabase.withRetry(
      (db) => db.reservedPackages.byKey(packageName).fetch(),
    );
  }

  /// Lists the currently reserved package names. A reserved package prefix is a regular name
  /// that ends with `_` (underscore).
  ///
  /// List the prefixes in descending length for easier matching.
  Future<List<String>> listReservedPackagePrefixes() async {
    return await cache.reservedPackagePrefixes().get(() async {
          final list = <String>[];
          final rows = await primaryDatabase.withRetry(
            (db) => db.reservedPackages.fetch(),
          );
          for (final row in rows) {
            if (row.name.endsWith('_')) {
              list.add(row.name);
            }
          }
          list.sort((a, b) {
            if (a.length != b.length) {
              return -a.length.compareTo(b.length);
            }
            return a.compareTo(b);
          });
          return list;
        })
        as List<String>;
  }

  /// Inserts (or updates) the [PackageTombstone] in SQL.
  ///
  /// When [includeSqlVersions] is set, the versions of the package currently
  /// in SQL are read and merged with [versions].
  ///
  /// Returns the stored versions.
  Future<Set<String>> insertPackageTombstone({
    required String name,
    required DateTime moderatedAt,
    required String? publisherId,
    required List<String> uploaders,
    required Iterable<String> versions,
    bool includeSqlVersions = false,
  }) async {
    final stored = <String>{...versions};
    if (includeSqlVersions) {
      final rows = await primaryDatabase.withRetry(
        (db) => db.packageVersions
            .where((v) => v.package.equalsValue(name))
            .select((v) => (v.version,))
            .fetch(),
      );
      stored.addAll(rows);
    }
    await primaryDatabase.withRetry(
      (db) => db.packageTombstones
          .upsertValue(
            name: name,
            moderatedAt: moderatedAt,
            publisherId: publisherId,
            uploadersJson: JsonValue(uploaders),
            versionsJson: JsonValue(stored.toList()),
          )
          .execute(),
    );
    return stored;
  }

  /// Deletes the [PackageTombstone] from SQL.
  Future<void> deletePackageTombstone(String packageName) async {
    await primaryDatabase.withRetry(
      (db) => db.packageTombstones.delete(packageName).execute(),
    );
  }

  /// Creates or updates the reserved package, keeping the original
  /// `createdAt` of an existing entry.
  Future<void> upsertReservedPackage(
    String packageName,
    List<String> emails,
  ) async {
    await primaryDatabase.withRetry(
      (db) => db.reservedPackages
          .insertValue(
            name: packageName,
            createdAt: clock.now().toUtc(),
            emailsJson: JsonValue(emails),
          )
          .onConflict(.primaryKey)
          .update((row, excluded, set) => set(emailsJson: excluded.emailsJson))
          .execute(),
    );
  }

  /// Deletes the reserved package.
  Future<void> deleteReservedPackage(String packageName) async {
    await primaryDatabase.withRetry(
      (db) => db.reservedPackages.delete(packageName).execute(),
    );
  }

  /// Upserts the [assets] into SQL.
  Future<void> upsertPackageVersionAssetsToSql(
    Iterable<PackageVersionAsset> assets,
  ) async {
    await primaryDatabase.transactWithRetry((db) async {
      for (final a in assets) {
        await _upsertAsset(db, a);
      }
    });
  }

  Future<void> _upsertAsset(
    Database<PrimarySchema> db,
    PackageVersionAsset a,
  ) async {
    await db.packageVersionAssets
        .upsertValue(
          package: a.package!,
          version: a.version!,
          kind: a.kind!,
          updatedAt: a.updated!,
          // Historical Datastore entities may contain NUL bytes, which PostgreSQL
          // text columns reject.
          path: (a.path ?? '').replaceAll('\u0000', ''),
          textContent: (a.textContent ?? '').replaceAll('\u0000', ''),
        )
        .execute();
  }

  /// Mirrors the Datastore [PackageVersionAsset] into SQL if it is missing or
  /// stale, and removes the SQL row if the entity does not exist.
  Future<void> mirrorPackageVersionAssetToSqlByKey(
    String package,
    String version,
    String kind,
  ) async {
    final qvk = QualifiedVersionKey(package: package, version: version);
    final asset = await db.lookupOrNull<PackageVersionAsset>(
      db.emptyKey.append(PackageVersionAsset, id: qvk.assetId(kind)),
    );
    final existing = await primaryDatabase.withRetry(
      (db) => db.packageVersionAssets
          .where((a) => a.package.equalsValue(package))
          .where((a) => a.version.equalsValue(version))
          .where((a) => a.kind.equalsValue(kind))
          .select((a) => (a.updatedAt,))
          .fetch(),
    );
    final sqlUpdatedAt = existing.isEmpty ? null : existing.first;
    if (asset == null) {
      if (sqlUpdatedAt != null) {
        await primaryDatabase.withRetry(
          (db) =>
              db.packageVersionAssets.delete(package, version, kind).execute(),
        );
      }
      return;
    }
    if (sqlUpdatedAt != null && sqlUpdatedAt.isAtSameMomentAs(asset.updated!)) {
      return;
    }
    await upsertPackageVersionAssetsToSql([asset]);
  }

  /// Deletes the assets of [package] from SQL, limited to [version] if given.
  Future<void> deletePackageVersionAssetsFromSql(
    String package, {
    String? version,
  }) async {
    await primaryDatabase.withRetry(
      (db) => db.packageVersionAssets
          .where(
            (a) => version == null
                ? a.package.equalsValue(package)
                : a.package.equalsValue(package) &
                      a.version.equalsValue(version),
          )
          .delete()
          .execute(),
    );
  }

  /// Copies [PackageVersionAsset] entries from Datastore into SQL, for entries
  /// that are not yet present in SQL (or are stale), and removes SQL rows that
  /// have no matching Datastore entry.
  ///
  /// The work is done package-by-package: the existing SQL state is read with a
  /// single query (without the `text_content` column), and only the missing or
  /// stale entries are upserted.
  Future<int> backfillPackageVersionAssetsSqlFromDatastore() async {
    var count = 0;
    await for (final packageName in datastoreAllPackageNames()) {
      final existing = <(String, String), DateTime>{};
      final rows = await primaryDatabase.withRetry(
        (db) => db.packageVersionAssets
            .where((a) => a.package.equalsValue(packageName))
            .select((a) => (a.version, a.kind, a.updatedAt))
            .fetch(),
      );
      for (final (version, kind, updatedAt) in rows) {
        existing[(version, kind)] = updatedAt;
      }

      final stale = <PackageVersionAsset>[];
      final query = db.query<PackageVersionAsset>()
        ..filter('package =', packageName);
      await for (final a in query.run()) {
        final sqlUpdatedAt = existing.remove((a.version!, a.kind!));
        if (sqlUpdatedAt == null ||
            !sqlUpdatedAt.isAtSameMomentAs(a.updated!)) {
          stale.add(a);
        }
      }

      if (stale.isNotEmpty) {
        await upsertPackageVersionAssetsToSql(stale);
        count += stale.length;
      }
      if (existing.isNotEmpty) {
        // The remaining entries have no matching Datastore entity.
        await primaryDatabase.transactWithRetry((db) async {
          for (final (version, kind) in existing.keys) {
            await db.packageVersionAssets
                .delete(packageName, version, kind)
                .execute();
          }
        });
        count += existing.length;
      }
    }
    return count;
  }

  /// Upserts the [package] and the touched [versions] into SQL.
  ///
  /// The [deletedVersions] are removed in the same transaction.
  ///
  /// The [assets] are upserted in the same transaction, after the versions.
  ///
  /// If the [package] is not yet present in SQL, all of its versions are
  /// loaded from Datastore and upserted, otherwise the package row would be
  /// created without its versions (and the backfill would skip it).
  Future<void> mirrorPackageToSql(
    Package package, {
    Iterable<PackageVersion> versions = const [],
    Iterable<String> deletedVersions = const [],
    Iterable<PackageVersionAsset> assets = const [],
  }) async {
    final existing = await primaryDatabase.withRetry(
      (db) => db.packages.byKey(package.name!).fetch(),
    );
    if (existing == null) {
      final deleted = deletedVersions.toSet();
      versions = {
        for (final v in await datastoreVersionsOfPackage(package.name!))
          v.version!: v,
        for (final v in versions) v.version!: v,
      }.values.where((v) => !deleted.contains(v.version));
    }
    await primaryDatabase.transactWithRetry((db) async {
      await _upsertPackage(db, package);
      for (final version in deletedVersions) {
        await db.packageVersions.delete(package.name!, version).execute();
      }
      for (final v in versions) {
        await _upsertPackageVersion(db, v);
      }
      for (final a in assets) {
        await _upsertAsset(db, a);
      }
    });
  }

  /// Upserts the [p] row and syncs its uploaders.
  ///
  /// The likes count is set on insert only, SQL owns it afterwards.
  ///
  /// The existing row is overwritten only if it is not newer than [p]:
  /// concurrent mirror calls may carry stale snapshots, and they must not
  /// overwrite the newer state. The comparison is part of the upsert statement,
  /// so it is atomic with the write.
  Future<void> _upsertPackage(Database<PrimarySchema> db, Package p) async {
    await db.packages
        .insertValue(
          name: p.name!,
          createdAt: p.created!,
          updatedAt: p.updated!,
          lastVersionPublishedAt: p.lastVersionPublished!,
          latestVersion: p.latestVersion!,
          latestPublishedAt: p.latestPublished,
          latestPrereleaseVersion: p.latestPrereleaseVersion,
          latestPrereleasePublishedAt: p.latestPrereleasePublished,
          latestPreviewVersion: p.latestPreviewVersion,
          latestPreviewPublishedAt: p.latestPreviewPublished,
          publisherId: p.publisherId,
          versionsCount: p.versionCount,
          likesCount: p.likes,
          isDiscontinued: p.isDiscontinued,
          replacedBy: p.replacedBy,
          isUnlisted: p.isUnlisted,
          isModerated: p.isModerated,
          moderatedAt: p.moderatedAt,
          isAdminDeleted: p.isAdminDeleted,
          adminDeletedAt: p.adminDeletedAt,
          assignedTagsJson: JsonValue(p.assignedTags ?? const <String>[]),
          deletedVersionsJson: JsonValue(p.deletedVersions ?? const <String>[]),
          publishingConfigJson: p.publishingConfig == null
              ? null
              : JsonValue(p.publishingConfig!.toJson()),
          latestAdvisoryAt: p.latestAdvisory,
        )
        .onConflict(.primaryKey)
        .update(
          (row, excluded, set) => set(
            createdAt: excluded.createdAt,
            updatedAt: excluded.updatedAt,
            lastVersionPublishedAt: excluded.lastVersionPublishedAt,
            latestVersion: excluded.latestVersion,
            latestPublishedAt: excluded.latestPublishedAt,
            latestPrereleaseVersion: excluded.latestPrereleaseVersion,
            latestPrereleasePublishedAt: excluded.latestPrereleasePublishedAt,
            latestPreviewVersion: excluded.latestPreviewVersion,
            latestPreviewPublishedAt: excluded.latestPreviewPublishedAt,
            publisherId: excluded.publisherId,
            versionsCount: excluded.versionsCount,
            isDiscontinued: excluded.isDiscontinued,
            replacedBy: excluded.replacedBy,
            isUnlisted: excluded.isUnlisted,
            isModerated: excluded.isModerated,
            moderatedAt: excluded.moderatedAt,
            isAdminDeleted: excluded.isAdminDeleted,
            adminDeletedAt: excluded.adminDeletedAt,
            assignedTagsJson: excluded.assignedTagsJson,
            deletedVersionsJson: excluded.deletedVersionsJson,
            publishingConfigJson: excluded.publishingConfigJson,
            latestAdvisoryAt: excluded.latestAdvisoryAt,
          ),
        )
        .where(
          (row, excluded) => row.updatedAt.isAfter(excluded.updatedAt).not(),
        )
        .execute();
    // The row is either written by this call (and locked by this transaction),
    // or it was newer: in the latter case the uploaders must not be touched.
    final current = await db.packages.byKey(p.name!).fetch();
    if (current == null || current.updatedAt.isAfter(p.updated!)) {
      return;
    }
    await _syncPackageUploaders(db, p.name!, p.uploaders ?? const []);
  }

  /// Makes the uploader rows of [package] match [uploaders].
  ///
  /// Must run after the package row is written, because of the foreign key.
  Future<void> _syncPackageUploaders(
    Database<PrimarySchema> db,
    String package,
    List<String> uploaders,
  ) async {
    final wanted = uploaders.toSet();
    final existing =
        (await db.packageUploaders
                .where((u) => u.package.equalsValue(package))
                .select((u) => (u.userId,))
                .fetch())
            .toSet();

    final toAdd = wanted.difference(existing);
    if (toAdd.isNotEmpty) {
      await db.packageUploaders
          .insertValuesMapped(
            toAdd,
            package: (_) => package,
            userId: (userId) => userId,
          )
          .execute();
    }

    final toRemove = existing.difference(wanted);
    if (toRemove.isNotEmpty) {
      await db.packageUploaders
          .where(
            (u) =>
                u.package.equalsValue(package) &
                toRemove
                    .map((userId) => u.userId.equalsValue(userId))
                    .reduce((a, b) => a | b),
          )
          .delete()
          .execute();
    }
  }

  Future<void> _upsertPackageVersion(
    Database<PrimarySchema> db,
    PackageVersion v,
  ) async {
    await db.packageVersions
        .upsertValue(
          package: v.package,
          version: v.version!,
          createdAt: v.created!,
          sha256: v.sha256 == null ? null : Uint8List.fromList(v.sha256!),
          // Pubspecs may contain NUL characters (e.g. YAML `"\0"` escapes),
          // which PostgreSQL jsonb values reject.
          pubspecJson: JsonValue(_stripNul(jsonDecode(v.pubspec!.jsonString))),
          librariesJson: JsonValue(_stripNul(v.libraries ?? const <String>[])),
          uploader: v.uploader!,
          publisherId: v.publisherId,
          isRetracted: v.isRetracted,
          retractedAt: v.retracted,
          isModerated: v.isModerated,
          moderatedAt: v.moderatedAt,
          isAdminDeleted: v.isAdminDeleted,
          adminDeletedAt: v.adminDeletedAt,
          provenanceJson: v.provenance == null
              ? null
              : JsonValue(v.provenance!.toJson()),
          slsaLevel: v.slsaLevel,
        )
        .execute();
  }

  /// Deletes the [package] and all of its versions from SQL.
  ///
  /// The version and uploader rows are removed by the foreign key cascade.
  Future<void> deletePackageFromSql(String package) async {
    await primaryDatabase.withRetry(
      (db) => db.packages.delete(package).execute(),
    );
  }

  /// Copies [Package] and [PackageVersion] entries from Datastore into SQL,
  /// for packages that are missing or differ in `updated` or version rows,
  /// and removes SQL rows that have no matching Datastore entry.
  Future<int> backfillPackagesSqlFromDatastore() async {
    var count = 0;
    final sqlState = <String, DateTime>{};
    final rows = await primaryDatabase.withRetry(
      (db) => db.packages.select((p) => (p.name, p.updatedAt)).fetch(),
    );
    for (final (name, updatedAt) in rows) {
      sqlState[name] = updatedAt;
    }
    // Version flags per package, to detect missing, extra or differently
    // flagged version rows (including moderated and admin-deleted ones).
    final sqlVersionFlags = <String, Map<String, _VersionFlags>>{};
    final versionRows = await primaryDatabase.withRetry(
      (db) => db.packageVersions
          .select(
            (v) => (
              v.package,
              v.version,
              v.isRetracted,
              v.isModerated,
              v.isAdminDeleted,
            ),
          )
          .fetch(),
    );
    for (final (package, version, retracted, moderated, deleted)
        in versionRows) {
      (sqlVersionFlags[package] ??= {})[version] = (
        retracted,
        moderated,
        deleted,
      );
    }

    await for (final p in datastoreAllPackages()) {
      final name = p.name!;
      final sql = sqlState.remove(name);
      final versions = await datastoreVersionsOfPackage(name);
      final datastoreFlags = <String, _VersionFlags>{
        for (final v in versions)
          v.version!: (v.isRetracted, v.isModerated, v.isAdminDeleted),
      };
      if (sql != null &&
          sql.isAtSameMomentAs(p.updated!) &&
          _versionFlagsEquality.equals(
            sqlVersionFlags[name] ?? {},
            datastoreFlags,
          )) {
        continue;
      }
      await primaryDatabase.transactWithRetry((db) async {
        await _upsertPackage(db, p);
        final versionNames = <String>{};
        for (final v in versions) {
          await _upsertPackageVersion(db, v);
          versionNames.add(v.version!);
        }
        final existing = await db.packageVersions
            .where((v) => v.package.equalsValue(name))
            .select((v) => (v.version,))
            .fetch();
        for (final version in existing) {
          if (!versionNames.contains(version)) {
            await db.packageVersions.delete(name, version).execute();
          }
        }
      });
      count++;
    }

    // The remaining entries have no matching Datastore entity.
    for (final name in sqlState.keys) {
      await deletePackageFromSql(name);
      count++;
    }
    return count;
  }

  /// Looks up a package by name.
  Future<List<Package>> lookupPackages(Iterable<String> packageNames) async {
    return (await db.lookup(
      packageNames.map((p) => db.emptyKey.append(Package, id: p)).toList(),
    )).cast();
  }

  /// List all packages where the [userId] is an uploader.
  Future<PackageListPage> listPackagesForUser(
    String userId, {
    String? next,
    int limit = 10,
  }) async {
    final names = await primaryDatabase.withRetry(
      (db) => db.packageUploaders
          .where(
            (u) =>
                u.userId.equalsValue(userId) &
                u.package.greaterThanOrEqualValue(next ?? ''),
          )
          .orderBy((u) => [(u.package, Order.ascending)])
          .limit(limit + 1)
          .select((u) => (u.package,))
          .fetch(),
    );
    return PackageListPage(
      packages: names.take(limit).toList(),
      nextPackage: names.length <= limit ? null : names.last,
    );
  }

  /// Streams package names where the [userId] is an uploader.
  Stream<String> streamPackagesWhereUserIsUploader(
    String userId, {
    int pageSize = 100,
  }) async* {
    var page = await listPackagesForUser(userId, limit: pageSize);
    while (page.packages.isNotEmpty) {
      yield* Stream.fromIterable(page.packages);
      if (page.nextPackage == null) {
        break;
      } else {
        page = await listPackagesForUser(userId, next: page.nextPackage);
      }
    }
  }

  /// Returns the cached list of package names, where the [userId] is an uploader
  /// (package is not under a publisher).
  Future<List<String>> cachedPackagesWhereUserIsUploader(String userId) async {
    final list = await cache.userUploaderOfPackages(userId).get(() async {
      return await streamPackagesWhereUserIsUploader(
        userId,
      ).take(1000).toList();
    });
    return list as List<String>;
  }

  /// Looks up a specific package version.
  ///
  /// Returns null if the version is invalid or does not exist.
  Future<PackageVersionRow?> lookupPackageVersion(
    String package,
    String version,
  ) async {
    final canonicalVersion = canonicalizeVersion(version);
    if (canonicalVersion == null) return null;
    return await primaryDatabase.withRetry(
      (db) => db.packageVersions.byKey(package, canonicalVersion).fetch(),
    );
  }

  /// Returns the list of `AssetKind` values that exist for [package] [version].
  ///
  /// Returns `null` if the [version] is not semantic or the package version
  /// does not exist in SQL.
  Future<List<String>?> getAssets(String package, String version) async {
    final canonicalVersion = canonicalizeVersion(version);
    if (canonicalVersion == null) return null;
    final assets = await cache
        .packageVersionAssetKinds(package, canonicalVersion)
        .obtain(() async {
          return await primaryDatabase.withRetry((db) async {
            final kinds = await db.packageVersionAssets
                .where(
                  (a) =>
                      a.package.equalsValue(package) &
                      a.version.equalsValue(canonicalVersion),
                )
                .orderBy((a) => [(a.kind, Order.ascending)])
                .select((a) => (a.kind,))
                .fetch();
            if (kinds.isNotEmpty) return kinds;
            final versionRow = await db.packageVersions
                .byKey(package, canonicalVersion)
                .select((pv) => (pv.version,))
                .fetch();
            return versionRow == null ? null : const <String>[];
          });
        });
    return assets;
  }

  /// Looks up a package version's asset in SQL.
  ///
  /// Returns null if the [version] is not semantic or the asset does not exist.
  Future<PackageVersionAssetRow?> lookupPackageVersionAsset(
    String package,
    String version,
    String assetKind,
  ) async {
    final canonicalVersion = canonicalizeVersion(version);
    if (canonicalVersion == null) return null;
    await mirrorPackageVersionAssetToSqlByKey(
      package,
      canonicalVersion,
      assetKind,
    );
    return await primaryDatabase.withRetry(
      (db) => db.packageVersionAssets
          .byKey(package, canonicalVersion, assetKind)
          .fetch(),
    );
  }

  /// Looks up the qualified [versions].
  ///
  /// The returned list has the same length and order as [versions] (including
  /// duplicates), and missing versions are returned as null.
  Future<List<PackageVersionRow?>> lookupVersions(
    Iterable<QualifiedVersionKey> versions,
  ) async {
    final keys = versions.map((k) => (k.package!, k.version!)).toList();
    if (keys.isEmpty) return [];
    final uniqueKeys = keys.toSet();
    final byKey = <(String, String), PackageVersionRow>{};
    // Chunking keeps the generated SQL expression shallow.
    for (final chunk in uniqueKeys.slices(100)) {
      final rows = await primaryDatabase.withRetry(
        (db) => db.packageVersions
            .where(
              (pv) => chunk
                  .map(
                    (k) =>
                        pv.package.equalsValue(k.$1) &
                        pv.version.equalsValue(k.$2),
                  )
                  .reduce((a, b) => a | b),
            )
            .fetch(),
      );
      for (final r in rows) {
        byKey[(r.package, r.version)] = r;
      }
    }
    return keys.map((k) => byKey[k]).toList();
  }

  /// Looks up all versions of a package.
  Future<List<PackageVersionRow>> versionsOfPackage(String packageName) async {
    return await primaryDatabase.withRetry(
      (db) => db.packageVersions
          .where((v) => v.package.equalsValue(packageName))
          .orderBy((v) => [(v.version, Order.ascending)])
          .fetch(),
    );
  }

  /// Looks up all versions of a package from Datastore (only for mirroring
  /// and integrity checks).
  Future<List<PackageVersion>> datastoreVersionsOfPackage(
    String packageName,
  ) async {
    final packageKey = db.emptyKey.append(Package, id: packageName);
    return await db
        .query<PackageVersion>(ancestorKey: packageKey)
        .run()
        .toList();
  }

  /// Looks up the most recently published [limit] versions of a package.
  Future<List<PackageVersionRow>> latestVersionsOfPackage(
    String packageName, {
    required int limit,
  }) async {
    return await primaryDatabase.withRetry(
      (db) => db.packageVersions
          .where((v) => v.package.equalsValue(packageName))
          .orderBy(
            (v) => [
              (v.createdAt, Order.descending),
              (v.version, Order.descending),
            ],
          )
          .limit(limit)
          .fetch(),
    );
  }

  /// List retractable versions.
  Future<List<PackageVersionRow>> listRetractableVersions(
    String package,
  ) async {
    final threshold = clock.now().toUtc().subtract(const Duration(days: 7));
    return await primaryDatabase.withRetry(
      (db) => db.packageVersions
          .where((v) => v.package.equalsValue(package))
          .where((v) => v.isRetracted.not())
          .where((v) => v.createdAt > toExpr(threshold))
          .orderBy((v) => [(v.version, Order.ascending)])
          .fetch(),
    );
  }

  /// List versions that are retracted and the retraction is recent, it can be undone.
  Future<List<PackageVersionRow>> listRecentlyRetractedVersions(
    String package,
  ) async {
    final threshold = clock.now().toUtc().subtract(const Duration(days: 7));
    return await primaryDatabase.withRetry(
      (db) => db.packageVersions
          .where((v) => v.package.equalsValue(package))
          .where((v) => v.isRetracted)
          .where((v) => v.retractedAt.asNotNull() > toExpr(threshold))
          .orderBy((v) => [(v.version, Order.ascending)])
          .fetch(),
    );
  }

  /// Get a [Uri] which can be used to download a tarball of the pub package.
  Future<Uri> downloadUrl(String package, String version) async {
    InvalidInputException.checkSemanticVersion(version);
    final cv = canonicalizeVersion(version)!;
    final object = 'latest/api/archives/$package-$cv.tar.gz';
    if (envConfig.isRunningLocally) {
      return Uri.parse(_exportedApiBucket.objectUrl(object));
    }
    return Uri.parse(
      urls.pkgArchiveDownloadUrl(
        package,
        cv,
        baseUri: activeConfiguration.primarySiteUri,
      ),
    );
  }

  /// Updates the stable, prerelease and preview versions of [package].
  ///
  /// Returns true if the values did change.
  Future<bool> updatePackageVersions(
    String package, {
    Version? dartSdkVersion,
    Version? flutterSdkVersion,
  }) async {
    _logger.info("Checking Package's versions fields for package `$package`.");
    final pkgKey = db.emptyKey.append(Package, id: package);
    dartSdkVersion ??= (await getCachedDartSdkVersion(
      lastKnownStable: toolStableDartSdkVersion,
    )).semanticVersion;
    flutterSdkVersion ??= (await getCachedFlutterSdkVersion(
      lastKnownStable: toolStableFlutterSdkVersion,
    )).semanticVersion;

    // ordered version list by publish date
    final versions = await db
        .query<PackageVersion>(ancestorKey: pkgKey)
        .run()
        .toList();

    Package? updatedPackage;
    final updated = await withRetryTransaction(db, (tx) async {
      final p = await tx.lookupOrNull<Package>(pkgKey);
      if (p == null) {
        throw NotFoundException.resource('package "$package"');
      }

      final changed = p.updateVersions(
        versions,
        dartSdkVersion: dartSdkVersion!,
        flutterSdkVersion: flutterSdkVersion!,
      );

      if (!changed) {
        _logger.info('No version field updates for package `$package`.');
        return false;
      }

      _logger.info('Updating version fields for package `$package`.');
      tx.insert(p);
      updatedPackage = p;
      return true;
    });
    if (updatedPackage != null) {
      await mirrorPackageToSql(updatedPackage!);
    }
    if (updated) {
      triggerPackagePostUpdates(
        package,
        skipReanalysis: true,
        skipExport: true,
      );
    }
    return updated;
  }

  /// Updates the stable, prerelease and preview versions of all package.
  ///
  /// Return the number of updated packages.
  Future<int> updateAllPackageVersions({
    Version? dartSdkVersion,
    int? concurrency,
  }) async {
    final pool = Pool(concurrency ?? 1);
    var count = 0;
    final futures = <Future>[];
    await for (final package in allPackageNames()) {
      final f = pool.withResource(() async {
        final updated = await updatePackageVersions(
          package,
          dartSdkVersion: dartSdkVersion,
        );
        if (updated) count++;
      });
      futures.add(f);
    }
    await Future.wait(futures);
    await pool.close();
    return count;
  }

  /// Returns the package options.
  Future<api.PkgOptions> getPackageOptions(String package) async {
    checkPackageVersionParams(package);
    final p = await packageBackend.lookupPackageRow(package);
    if (p == null) {
      throw NotFoundException.resource(package);
    }
    return api.PkgOptions(
      isDiscontinued: p.isDiscontinued,
      replacedBy: p.replacedBy,
      isUnlisted: p.isUnlisted,
    );
  }

  /// Updates [options] on [package].
  Future<void> updateOptions(String package, api.PkgOptions options) async {
    final authenticatedUser = await requireAuthenticatedWebUser();
    final user = authenticatedUser.user;
    // Validate replacedBy parameter
    final replacedBy = options.replacedBy?.trim() ?? '';
    InvalidInputException.check(
      package != replacedBy,
      '"replacedBy" must point to a different package.',
    );
    if (replacedBy.isNotEmpty) {
      InvalidInputException.check(
        options.isDiscontinued == true,
        '"replacedBy" must be set only with "isDiscontinued": true.',
      );

      final rp = await lookupPackage(replacedBy);
      InvalidInputException.check(
        rp != null && rp.isVisible,
        'Package specified by "replaceBy" does not exists.',
      );
      InvalidInputException.check(
        rp != null && !rp.isDiscontinued,
        'Package specified by "replaceBy" must not be discontinued.',
      );
    }

    await _requirePackageAdmin(package, user.userId);
    final pkgKey = db.emptyKey.append(Package, id: package);
    AuditLogRecord? auditLogRecord;
    Package? updatedPackage;
    await withRetryTransaction(db, (tx) async {
      final p = await tx.lookupValue<Package>(pkgKey);

      final optionsChanges = <String>[];
      if (options.isDiscontinued != null &&
          options.isDiscontinued != p.isDiscontinued) {
        p.isDiscontinued = options.isDiscontinued!;
        if (!p.isDiscontinued) {
          p.replacedBy = null;
        }
        optionsChanges.add('discontinued');
      }
      if (options.isDiscontinued == true &&
          (p.replacedBy ?? '') != replacedBy) {
        p.replacedBy = replacedBy.isEmpty ? null : replacedBy;
        optionsChanges.add('replacedBy');
      }
      if (options.isUnlisted != null && options.isUnlisted != p.isUnlisted) {
        p.isUnlisted = options.isUnlisted!;
        optionsChanges.add('unlisted');
      }

      if (optionsChanges.isEmpty) {
        return;
      }

      p.updated = clock.now().toUtc();
      _logger.info(
        'Updating $package options: '
        'isDiscontinued: ${p.isDiscontinued} '
        'isUnlisted: ${p.isUnlisted}',
      );
      tx.insert(p);
      updatedPackage = p;
      auditLogRecord = await AuditLogRecord.packageOptionsUpdated(
        agent: authenticatedUser,
        package: p.name!,
        publisherId: p.publisherId,
        options: optionsChanges,
      );
      tx.insert(auditLogRecord!);
    });
    if (auditLogRecord != null) {
      await auditBackend.migrateToSql(auditLogRecord!);
    }
    if (updatedPackage != null) {
      await mirrorPackageToSql(updatedPackage!);
    }
    triggerPackagePostUpdates(package, skipArchiveExport: true);
  }

  /// Updates [options] on [package]/[version], assuming the current user
  /// has proper rights, and the option change is allowed.
  Future<void> updatePackageVersionOptions(
    String package,
    String version,
    api.VersionOptions options,
  ) async {
    final authenticatedUser = await requireAuthenticatedWebUser();
    final user = authenticatedUser.user;

    final pkg = await _requirePackageAdmin(package, user.userId);
    final pkgKey = db.emptyKey.append(Package, id: package);
    final versionKey = pkgKey.append(PackageVersion, id: version);
    AuditLogRecord? auditLogRecord;
    Package? updatedPackage;
    PackageVersion? updatedVersion;
    await withRetryTransaction(db, (tx) async {
      final p = await tx.lookupValue<Package>(pkgKey);
      final pv = await tx.lookupOrNull<PackageVersion>(versionKey);
      if (pv == null) {
        throw NotFoundException.resource(version);
      }
      if (pv.isNotVisible) {
        throw ModeratedException.packageVersion(package, version);
      }

      if (options.isRetracted != null &&
          options.isRetracted != pv.isRetracted) {
        if (options.isRetracted!) {
          InvalidInputException.check(
            pv.canBeRetracted,
            'Can\'t retract package "$package" version "$version".',
          );
        } else {
          InvalidInputException.check(
            pv.canUndoRetracted,
            'Can\'t undo retraction of package "$package" version "$version".',
          );
        }
        auditLogRecord = await doUpdateRetractedStatus(
          authenticatedUser,
          tx,
          p,
          pv,
          options.isRetracted!,
        );
        updatedPackage = p;
        updatedVersion = pv;
      }
    });
    if (auditLogRecord != null) {
      await auditBackend.migrateToSql(auditLogRecord!);
    }
    if (updatedPackage != null) {
      await mirrorPackageToSql(updatedPackage!, versions: [updatedVersion!]);
    }
    await purgeScorecardData(
      package,
      version,
      isLatest: pkg.latestVersion == version,
    );
    triggerPackagePostUpdates(package);
  }

  /// Verifies an update to the credential-less publishing settings and
  /// updates the Datastore entity if everything is valid.
  Future<api.PkgPublishingConfig> setAutomatedPublishing(
    String package,
    api.PkgPublishingConfig body,
  ) async {
    final authenticatedUser = await requireAuthenticatedWebUser();
    final user = authenticatedUser.user;
    await _requirePackageAdmin(package, user.userId);
    final pkgKey = db.emptyKey.append(Package, id: package);
    AuditLogRecord? auditLogRecord;
    Package? updatedPackage;
    final result = await withRetryTransaction(db, (tx) async {
      final p = await tx.lookupValue<Package>(pkgKey);
      final githubConfig = body.github;
      final gcpConfig = body.gcp;
      final manualConfig = body.manual;
      final attestationConfig = body.attestation;

      if (githubConfig != null) {
        final isEnabled = githubConfig.isEnabled;

        InvalidInputException.check(
          githubConfig.isPushEventEnabled ||
              githubConfig.isWorkflowDispatchEventEnabled,
          'At least one of the events (`push` or `workflow_dispatch`) must be enabled.',
        );

        // normalize input values
        final repository = githubConfig.repository?.trim() ?? '';
        githubConfig.repository = repository.isEmpty ? null : repository;
        final tagPattern = githubConfig.tagPattern?.trim() ?? '';
        if (isEnabled) {
          verifyTagPattern(tagPattern: tagPattern);
        }
        githubConfig.tagPattern = tagPattern.isEmpty ? null : tagPattern;
        final environment = githubConfig.environment?.trim() ?? '';
        githubConfig.environment = environment.isEmpty ? null : environment;

        InvalidInputException.check(
          !isEnabled || repository.isNotEmpty,
          'The `repository` field must not be empty when enabled.',
        );

        if (repository.isNotEmpty) {
          final parts = repository.split('/');
          InvalidInputException.check(
            parts.length == 2,
            'The `repository` field must follow the `<owner>/<repository>` pattern.',
          );
          InvalidInputException.check(
            _validGitHubUserOrRepoRegExp.hasMatch(parts[0]) &&
                _validGitHubUserOrRepoRegExp.hasMatch(parts[1]),
            'The `repository` field has invalid characters.',
          );
        }

        InvalidInputException.check(
          !githubConfig.requireEnvironment || environment.isNotEmpty,
          'The `environment` field must not be empty when enabled.',
        );

        if (environment.isNotEmpty) {
          InvalidInputException.check(
            _validGitHubEnvironment.hasMatch(environment),
            'The `environment` field has invalid characters.',
          );
        }
      }
      if (gcpConfig != null) {
        final isEnabled = gcpConfig.isEnabled;
        // normalize input values
        final serviceAccountEmail = gcpConfig.serviceAccountEmail?.trim() ?? '';
        gcpConfig.serviceAccountEmail = serviceAccountEmail;

        InvalidInputException.check(
          !isEnabled || serviceAccountEmail.isNotEmpty,
          'The service account email field must not be empty when enabled.',
        );

        if (serviceAccountEmail.isNotEmpty) {
          InvalidInputException.check(
            isValidEmail(serviceAccountEmail),
            'The service account email is not valid: `$serviceAccountEmail`.',
          );

          InvalidInputException.check(
            serviceAccountEmail.endsWith('.gserviceaccount.com'),
            'The service account email must end with `.gserviceaccount.com`. '
            'If you have a different service account email, please create an issue at '
            'https://github.com/dart-lang/pub-dev',
          );
        }
      }

      // update lock
      final current = p.publishingConfig;
      final githubChanged =
          (githubConfig?.isEnabled != current?.githubConfig?.isEnabled) ||
          (githubConfig?.repository != current?.githubConfig?.repository);
      if (githubChanged) {
        p.publishingConfig?.githubLock = null;
      }
      final gcpChanged =
          (gcpConfig?.isEnabled != current?.gcpConfig?.isEnabled) ||
          (gcpConfig?.serviceAccountEmail !=
              current?.gcpConfig?.serviceAccountEmail);
      if (gcpChanged) {
        p.publishingConfig?.gcpLock = null;
      }

      // finalize changes
      final publishingConfig = p.publishingConfig ?? PublishingConfig();
      p.publishingConfig = publishingConfig;
      publishingConfig.githubConfig =
          githubConfig ?? publishingConfig.githubConfig;
      publishingConfig.gcpConfig = gcpConfig ?? publishingConfig.gcpConfig;
      publishingConfig.manualConfig =
          manualConfig ?? publishingConfig.manualConfig;
      publishingConfig.attestationConfig =
          attestationConfig ?? publishingConfig.attestationConfig;

      p.updated = clock.now().toUtc();
      tx.insert(p);
      auditLogRecord = await AuditLogRecord.packagePublicationAutomationUpdated(
        package: p.name!,
        publisherId: p.publisherId,
        userId: user.userId,
        userEmail: user.email,
      );
      tx.insert(auditLogRecord!);
      updatedPackage = p;
      return api.PkgPublishingConfig(
        github: p.publishingConfig!.githubConfig,
        gcp: p.publishingConfig!.gcpConfig,
        manual: p.publishingConfig!.manualConfig,
        attestation: p.publishingConfig!.attestationConfig,
      );
    });
    if (auditLogRecord != null) {
      await auditBackend.migrateToSql(auditLogRecord!);
    }
    if (updatedPackage != null) {
      await mirrorPackageToSql(updatedPackage!);
    }
    return result;
  }

  /// Updates the retracted status inside a transaction.
  ///
  /// This is a helper method, and should be used only after appropriate
  /// input validation.
  Future<AuditLogRecord> doUpdateRetractedStatus(
    AuthenticatedAgent agent,
    TransactionWrapper tx,
    Package p,
    PackageVersion pv,
    bool isRetracted,
  ) async {
    pv.isRetracted = isRetracted;
    pv.retracted = isRetracted ? clock.now() : null;

    // Update references to latest versions.
    final versions = await tx.query<PackageVersion>(p.key).run().toList();
    final currentDartSdk = await getCachedDartSdkVersion(
      lastKnownStable: toolStableDartSdkVersion,
    );
    final currentFlutterSdk = await getCachedFlutterSdkVersion(
      lastKnownStable: toolStableFlutterSdkVersion,
    );
    p.updateVersions(
      versions,
      dartSdkVersion: currentDartSdk.semanticVersion,
      flutterSdkVersion: currentFlutterSdk.semanticVersion,
      replaced: pv,
    );
    // Always update the "updated" timestamp, so these changes can be reflected
    // in exported API
    p.updated = clock.now().toUtc();

    _logger.info(
      'Updating ${p.name} ${pv.version} options: isRetracted: $isRetracted',
    );

    tx.insert(p);
    tx.insert(pv);
    final auditLogRecord = await AuditLogRecord.packageVersionOptionsUpdated(
      agent: agent,
      package: p.name!,
      version: pv.version!,
      publisherId: p.publisherId,
      options: ['retracted'],
    );
    tx.insert(auditLogRecord);
    return auditLogRecord;
  }

  /// Whether [userId] is a package admin (through direct uploaders list or
  /// publisher admin).
  ///
  /// Returns false if the user is not an admin.
  /// Returns false if the package is not visible e.g. blocked.
  Future<bool> isPackageAdmin(Package p, String userId) async {
    if (p.isNotVisible) {
      return false;
    }
    if (p.publisherId == null) {
      // SQL denial is final, a SQL grant is double-checked against Datastore.
      if (!(await lookupPackageUploaders(p.name!)).contains(userId)) {
        return false;
      }
      return p.containsUploader(userId);
    } else {
      return await publisherBackend.isMemberAdminById(p.publisherId!, userId);
    }
  }

  /// Same as [isPackageAdmin], but reads from the SQL [PackageRow].
  Future<bool> isPackageRowAdmin(PackageRow p, String userId) async {
    if (p.isNotVisible) {
      return false;
    }
    final publisherId = p.publisherId;
    if (publisherId == null) {
      // SQL denial is final, a SQL grant is double-checked against Datastore.
      if (!(await lookupPackageUploaders(p.name)).contains(userId)) {
        return false;
      }
      final entity = await lookupPackage(p.name);
      return entity != null &&
          entity.isVisible &&
          entity.publisherId == null &&
          entity.containsUploader(userId);
    }
    if (!await publisherBackend.isMemberAdminById(publisherId, userId)) {
      return false;
    }
    final entity = await lookupPackage(p.name);
    return entity != null &&
        entity.isVisible &&
        entity.publisherId == publisherId;
  }

  /// Returns the publisher info of a given package.
  Future<api.PackagePublisherInfo> getPublisherInfo(String packageName) async {
    checkPackageVersionParams(packageName);
    final package = await lookupPackageRow(packageName);
    if (package == null) {
      throw NotFoundException.resource('package "$packageName"');
    }
    return api.PackagePublisherInfo(publisherId: package.publisherId);
  }

  /// Returns the number of likes of a given package.
  Future<account_api.PackageLikesCount> getPackageLikesCount(
    String packageName,
  ) async {
    checkPackageVersionParams(packageName);
    final likes = await lookupLikesCount(packageName);
    if (likes == null) {
      throw NotFoundException.resource('package "$packageName"');
    }
    return account_api.PackageLikesCount(package: packageName, likes: likes);
  }

  /// Sets/updates the publisher of a package.
  Future<api.PackagePublisherInfo> setPublisher(
    String packageName,
    api.PackagePublisherInfo request,
  ) async {
    final newPublisherId = request.publisherId;
    InvalidInputException.checkNotNull(newPublisherId, 'publisherId');
    final authenticatedUser = await requireAuthenticatedWebUser();
    final user = authenticatedUser.user;

    final key = db.emptyKey.append(Package, id: packageName);
    final preTxPackage = await _requirePackageAdmin(packageName, user.userId);
    await requirePublisherAdmin(newPublisherId!, user.userId);
    if (preTxPackage.publisherId == newPublisherId) {
      // If desired publisherId is already the current publisherId, then we're already done.
      return api.PackagePublisherInfo(publisherId: preTxPackage.publisherId);
    }

    final preTxUploaderEmails = await _listAdminNotificationEmailsForPackage(
      preTxPackage.name,
      preTxPackage.publisherId,
    );
    final newPublisherAdminEmails = await publisherBackend.getAdminMemberEmails(
      newPublisherId,
    );
    final allAdminEmails = <String>{
      ...preTxUploaderEmails,
      ...newPublisherAdminEmails.nonNulls,
    };

    OutgoingEmail? email;
    String? currentPublisherId;
    AuditLogRecord? auditLogRecord;
    Package? updatedPackage;
    final rs = await withRetryTransaction(db, (tx) async {
      final package = await tx.lookupValue<Package>(key);
      if (package.publisherId == newPublisherId) {
        // If desired publisherId is already the current publisherId, then we're already done.
        return _asPackagePublisherInfo(package);
      }
      currentPublisherId = package.publisherId;
      package.publisherId = newPublisherId;
      package.uploaders?.clear();
      package.updated = clock.now().toUtc();

      tx.insert(package);
      updatedPackage = package;
      auditLogRecord = await AuditLogRecord.packageTransferred(
        userId: user.userId,
        userEmail: user.email,
        package: package.name!,
        fromPublisherId: currentPublisherId,
        toPublisherId: package.publisherId!,
      );
      tx.insert(auditLogRecord!);

      email = emailBackend.prepareEntity(
        createPackageTransferEmail(
          packageName: packageName,
          activeUserEmail: user.email!,
          oldPublisherId: currentPublisherId,
          newPublisherId: package.publisherId!,
          authorizedAdmins: allAdminEmails
              .map((email) => EmailAddress(email))
              .toList(),
        ),
      );
      tx.insert(email!);
      return _asPackagePublisherInfo(package);
    });
    if (auditLogRecord != null) {
      await auditBackend.migrateToSql(auditLogRecord!);
    }
    if (updatedPackage != null) {
      await mirrorPackageToSql(updatedPackage!);
    }
    await purgePublisherCache(newPublisherId);

    if (email != null) {
      await emailBackend.migrateToSql(email!);
      await emailBackend.trySendOutgoingEmail(email!);
    }
    if (currentPublisherId != null) {
      await purgePublisherCache(currentPublisherId!);
    }
    triggerPackagePostUpdates(
      packageName,
      skipReanalysis: true,
      skipArchiveExport: true,
    );
    return rs;
  }

  /// Returns the known versions of [package].
  /// The available versions are sorted by their semantic version number (ascending).
  ///
  /// Used in `pub` client for finding which versions exist.
  Future<api.PackageData> listVersions(String package) async {
    final pkg = await packageBackend.lookupPackageRow(package);
    if (pkg == null || pkg.isNotVisible) {
      throw NotFoundException.resource('package "$package"');
    }
    final packageVersions = (await packageBackend.versionsOfPackage(
      package,
    )).where((v) => v.isVisible).toList();
    if (packageVersions.isEmpty) {
      throw NotFoundException.resource('package "$package"');
    }
    packageVersions.sort(
      (a, b) => a.semanticVersion.compareTo(b.semanticVersion),
    );
    final latest = packageVersions.firstWhere(
      (pv) => pv.version == pkg.latestVersion,
      orElse: () => packageVersions.last,
    );
    return api.PackageData(
      name: package,
      isDiscontinued: pkg.isDiscontinued ? true : null,
      replacedBy: pkg.replacedBy,
      latest: latest.toApiVersionInfo(),
      versions: packageVersions.map((pv) => pv.toApiVersionInfo()).toList(),
      advisoriesUpdated: pkg.latestAdvisoryAt,
    );
  }

  /// Returns the known versions of [package] (via [listVersions]),
  /// getting it from cache if available.
  ///
  /// This returns gzipped UTF-8 encoded JSON.
  Future<List<int>> listVersionsGzCachedBytes(
    String package, {
    bool refreshVersionsCache = false,
  }) async {
    final entry = cache.packageDataGz(package);
    final cached = refreshVersionsCache ? null : await entry.get();
    if (cached != null) {
      return cached;
    }
    final data = await listVersions(package);
    final raw = jsonUtf8Encoder.convert(data.toJson());
    final zipped = gzip.encode(raw);
    await entry.set(zipped);
    return zipped;
  }

  /// Returns the known versions of [package] (via [listVersions]),
  /// getting it from the cache if available.
  ///
  ///  The available versions are sorted by their semantic version number (ascending).
  Future<api.PackageData> listVersionsCached(
    String package, {
    bool refreshVersionsCache = false,
  }) async {
    final data = await listVersionsGzCachedBytes(
      package,
      refreshVersionsCache: refreshVersionsCache,
    );
    return api.PackageData.fromJson(
      utf8JsonDecoder.convert(gzip.decode(data)) as Map<String, dynamic>,
    );
  }

  /// Lookup and return the API's version info object.
  ///
  /// Throws [NotFoundException] when the version is missing.
  Future<api.VersionInfo> lookupVersion(String package, String version) async {
    checkPackageVersionParams(package, version);
    final canonicalVersion = canonicalizeVersion(version);
    InvalidInputException.checkSemanticVersion(canonicalVersion);

    if (!await isPackageVisible(package)) {
      throw NotFoundException.resource('package "$package"');
    }
    final pv = await lookupPackageVersion(package, canonicalVersion!);
    if (pv == null) {
      throw NotFoundException.resource('version "$version"');
    }

    return pv.toApiVersionInfo();
  }

  /// Starts an upload, returning the parameters the client needs to upload the
  /// package archive.
  ///
  /// [redirectUrl] is the URL the client is redirected to when the archive has
  /// been uploaded, and [attestationUrlPrefix] is the URL prefix where the
  /// client may upload an attestation of the archive.
  Future<api.UploadInfo> startUpload(
    Uri redirectUrl, {
    required Uri attestationUrlPrefix,
  }) async {
    final restriction = await getUploadRestrictionStatus();
    if (restriction == UploadRestrictionStatus.noUploads) {
      throw PackageRejectedException.uploadRestricted();
    }
    _logger.info('Starting async upload.');
    // NOTE: We use an authenticated user scope here to ensure the uploading
    // user is authenticated. But we're not validating anything at this point
    // because we don't even know which package or version is going to be
    // uploaded.
    await requireAuthenticatedClient();

    final guid = createUuid();
    final String object = tmpObjectName(guid);
    final String bucket = _incomingBucket.bucketName;
    final Duration lifetime = const Duration(minutes: 10);

    final url = redirectUrl.resolve('?upload_id=$guid');

    _logger.info(
      'Redirecting pub client to google cloud storage (uuid: $guid)',
    );
    final uploadInfo = await uploadSigner.buildUpload(
      bucket,
      object,
      lifetime,
      successRedirectUrl: '$url',
    );
    return api.UploadInfo(
      url: uploadInfo.url,
      fields: uploadInfo.fields,
      attestationUrl: '$attestationUrlPrefix/$guid',
    );
  }

  /// Stores the attestation [bytes] uploaded for the upload with [uploadGuid].
  ///
  /// The attestation is stored next to the archive in the canonical bucket
  /// when the upload is finished, see [publishUploadedBlob].
  Future<void> uploadAttestation(String uploadGuid, List<int> bytes) async {
    final restriction = await getUploadRestrictionStatus();
    if (restriction == UploadRestrictionStatus.noUploads) {
      throw PackageRejectedException.uploadRestricted();
    }
    await requireAuthenticatedClient();
    InvalidInputException.check(
      _uuidRegExp.hasMatch(uploadGuid),
      'Invalid upload id.',
    );
    if (bytes.length > maxAttestationContentLength) {
      throw PackageRejectedException.attestationTooLarge(
        maxAttestationContentLength,
      );
    }
    // Verify that the bundle is a JSON object before storing it. It can only be
    // verified against the archive when the upload is finished.
    try {
      final decoded = jsonDecode(utf8.decode(bytes));
      if (decoded is! Map<String, dynamic>) {
        throw FormatException('Attestation bundle must be a JSON object.');
      }
    } on FormatException catch (e) {
      throw PackageRejectedException('Invalid attestation bundle format: $e');
    }

    _logger.info('Uploading attestation (uuid: $uploadGuid).');
    await uploadWithRetry(
      _incomingBucket,
      tmpAttestationObjectName(uploadGuid),
      bytes.length,
      () => Stream.value(bytes),
      metadata: ObjectMetadata(contentType: attestationContentType),
    );
  }

  /// Finishes the upload of a package and returns the list of messages
  /// related to the publishing.
  Future<List<String>> publishUploadedBlob(String uploadGuid) async {
    final restriction = await getUploadRestrictionStatus();
    if (restriction == UploadRestrictionStatus.noUploads) {
      throw PackageRejectedException.uploadRestricted();
    }
    final agent = await requireAuthenticatedClient();
    _logger.info('Finishing async upload (uuid: $uploadGuid)');
    _logger.info('Reading tarball from cloud storage.');

    return await withTempDirectory((Directory dir) async {
      // Check the existence of the uploaded file
      final uploadObjectName = tmpObjectName(uploadGuid);
      final attestationObjectName = tmpAttestationObjectName(uploadGuid);
      final info = await _incomingBucket.tryInfo(uploadObjectName);
      if (info?.length == null) {
        throw PackageRejectedException.archiveEmpty();
      }

      // Create a temporary copy that we will continue working with.
      // This will protect us against the unlikely scenario where the
      // uploaded blob changes during this processing.
      final workGuid = createUuid();
      final workObjectName = '${tmpObjectName(workGuid)}-$uploadGuid';
      try {
        await _storage.copyObjectWithRetry(
          _incomingBucket.absoluteObjectName(uploadObjectName),
          _incomingBucket.absoluteObjectName(workObjectName),
        );
      } catch (e, st) {
        _logger.warning('Failed to copy uploaded file to work object.', e, st);
        throw InvalidInputException(
          'Failed to copy uploaded file (uuid:$uploadGuid).',
        );
      }

      // Check the file size is within limits.
      if (info!.length > UploadSignerService.maxUploadSize) {
        throw PackageRejectedException.archiveTooLarge(
          UploadSignerService.maxUploadSize,
        );
      }

      final filename = '${dir.absolute.path}/tarball.tar.gz';
      await _incomingBucket.readWithRetry(
        workObjectName,
        (input) => _saveTarballToFS(input, filename),
      );
      _logger.info('Examining tarball content ($uploadGuid).');
      final sw = Stopwatch()..start();
      final file = File(filename);
      final fileLength = await file.length();
      if (fileLength != info.length) {
        _logger.warning(
          'Saved file length mismatch ($fileLength != ${info.length}).',
        );
        throw InvalidInputException(
          'Failed to save uploaded file: length mismatch.',
        );
      }
      final md5Hash = (await file.openRead().transform(md5).single).bytes;
      if (!md5Hash.byteToByteEquals(info.md5Hash)) {
        _logger.warning('Saved file md5 mismatch.');
        throw InvalidInputException(
          'Failed to save uploaded file: md5 mismatch.',
        );
      }
      final sha256Hash = (await file.openRead().transform(sha256).single).bytes;
      final archive = await summarizePackageArchive(
        filename,
        maxContentLength: maxAssetContentLength,
        maxArchiveSize: UploadSignerService.maxUploadSize,
        published: clock.now().toUtc(),
      );
      _logger.info('Package archive scanned in ${sw.elapsed}.');
      if (archive.hasIssues) {
        throw PackageRejectedException(archive.issues.first.message);
      }

      final pubspec = Pubspec.fromYaml(archive.pubspecContent!);
      await _verifyPackageName(name: pubspec.name, agent: agent);

      // Check if new packages are allowed to be uploaded.
      if (restriction == UploadRestrictionStatus.onlyUpdates &&
          !(await isPackageVisible(pubspec.name))) {
        throw PackageRejectedException.uploadRestricted();
      }

      // Check version format.
      final versionString = canonicalizeVersion(pubspec.nonCanonicalVersion);
      if (versionString == null) {
        throw InvalidInputException.canonicalizeVersionError(
          pubspec.nonCanonicalVersion,
        );
      }
      // TODO: check this in pkg/pub_package_reader too
      if (versionString != pubspec.nonCanonicalVersion) {
        throw InvalidInputException.nonCanonicalVersion(
          pubspec.nonCanonicalVersion,
          versionString,
        );
      }

      // Check canonical archive.
      final canonicalContentMatch = await matchArchiveContentInCanonical(
        pubspec.name,
        versionString,
        file,
      );
      if (canonicalContentMatch == ContentMatchStatus.different) {
        throw PackageRejectedException.versionExists(
          pubspec.name,
          versionString,
        );
      }

      // check existences of referenced packages
      for (final MapEntry(key: name, :value) in pubspec.dependencies.entries) {
        if (value is! pubspec_parse.HostedDependency) {
          // We disallow git/path dependencies elsewhere, but for the purpose
          // of checking of the dependency exists we can skip them.
          continue;
        }
        if (value.hosted?.url != null) {
          // we disallow hosted dependencies with a URL elsewhere, but for the
          // purpose of checking if the dependency exists, we skip them.
          continue;
        }
        if (isSdkPackage(name)) {
          continue;
        }
        if (nameTracker.hasPackage(name)) {
          continue;
        }
        // Note: When the name tracker has not yet updated its in-memory cache
        //       with recent packages, this check would cause a datastore lookup.
        if (await isPackageVisible(name)) {
          continue;
        }
        throw PackageRejectedException.dependencyDoesNotExists(name);
      }

      // Read and verify the attestation, if one was uploaded for this upload.
      // Note: the content has been validated to be a JSON object when it was
      //       uploaded, see [uploadAttestation].
      String? attestationContent;
      VersionProvenance? provenance;
      final hasAttestation =
          await _incomingBucket.tryInfo(attestationObjectName) != null;
      if (pubspec.provenance && !hasAttestation) {
        throw PackageRejectedException(
          'Package declares `provenance: true` in pubspec.yaml, so it must be '
          'published with a Sigstore attestation (`--with-attestation`).',
        );
      }
      if (hasAttestation && !pubspec.provenance) {
        throw PackageRejectedException(
          'Package was published with a Sigstore attestation, so '
          '`provenance: true` must be declared in pubspec.yaml.',
        );
      }
      if (hasAttestation) {
        attestationContent = utf8.decode(
          await _incomingBucket.readAsBytes(
            attestationObjectName,
            maxSize: maxAttestationContentLength,
          ),
        );
        _logger.info('Verifying package attestation ($uploadGuid).');
        final existingPackage = await lookupPackage(pubspec.name);
        final githubConfig = existingPackage?.publishingConfig?.githubConfig;
        final configuredGitHubRepository =
            (githubConfig != null && githubConfig.isEnabled)
            ? githubConfig.repository
            : null;

        // The signature is verified over the digest computed above from the
        // very file that is being published; the archive is not read again.
        //
        // Only failures attributable to the uploaded bundle are reported as a
        // failed result, anything else (e.g. the verifier not being available)
        // propagates and fails the request with a logged internal error.
        final verificationResult = attestationVerifier.verify(
          packageName: pubspec.name,
          packageVersion: Version.parse(versionString),
          archiveSha256: sha256Hash,
          bundleJson: attestationContent,
          pubspecRepository: pubspec.repository?.toString(),
          configuredGitHubRepository: configuredGitHubRepository,
        );
        if (!verificationResult.isValid) {
          throw PackageRejectedException(
            'Invalid package attestation: '
            '${verificationResult.errors.join(', ')}',
          );
        }
        // The verified facts are persisted with the version, so that neither
        // the package page nor later policy checks need to parse the bundle.
        provenance = verificationResult.toVersionProvenance();
        _logger.info(
          'Attestation verified successfully for ${pubspec.name} $versionString '
          'from repository ${verificationResult.repository}.',
        );
      }

      sw.reset();
      final entities = await _createUploadEntities(
        db,
        agent,
        archive,
        sha256Hash: sha256Hash,
        provenance: provenance,
      );
      final (version, uploadMessages) = await _performTarballUpload(
        entities: entities,
        agent: agent,
        archive: archive,
        objectName: workObjectName,
        hasCanonicalArchiveObject:
            canonicalContentMatch == ContentMatchStatus.same,
        attestationObjectName: attestationContent == null
            ? null
            : attestationObjectName,
      );
      _logger.info('Tarball uploaded in ${sw.elapsed}.');
      _logger.info('Removing temporary object $uploadGuid.');

      sw.reset();
      await _incomingBucket.deleteWithRetry(uploadObjectName);
      await _incomingBucket.deleteWithRetry(workObjectName);
      if (attestationContent != null) {
        await _incomingBucket.deleteWithRetry(attestationObjectName);
      }
      _logger.info('Temporary object removed in ${sw.elapsed}.');
      return [
        'Successfully uploaded '
            '${urls.pkgPageUrl(version.package, includeHost: true)} '
            'version ${version.version}, '
            'it may take up-to 10 minutes before the new version is available.',
        ...uploadMessages,
      ];
    });
  }

  /// Verify the package name defined in the newly uploaded archive file,
  /// and throw [PackageRejectedException] if it is not accepted.
  /// Some reasons to reject a name:
  /// - it is closely related to another package name,
  /// - it is already being blocked,
  /// - it is reserved for future internal use, but the current user is
  ///   not authorized to claim such package names.
  Future<void> _verifyPackageName({
    required String name,
    required AuthenticatedAgent agent,
  }) async {
    // Apply either the exact-name reserved package lookup, or the closest prefix (ending with '_').
    var reservedPackage = await lookupReservedPackage(name);
    if (reservedPackage == null) {
      // lookup prefixes
      final prefixes = await listReservedPackagePrefixes();
      for (final prefix in prefixes) {
        if (name.startsWith(prefix)) {
          reservedPackage = await lookupReservedPackage(prefix);
          break;
        }
      }
    }

    bool isAllowedUser = false;
    if (agent is AuthenticatedUser) {
      final email = agent.user.email;
      if (email != null) {
        final reservedEmails = reservedPackage?.emails ?? const <String>[];
        isAllowedUser =
            reservedEmails.contains(email) || email.endsWith('@google.com');
      }
    }

    final isReservedName =
        reservedPackage != null || matchesReservedPackageName(name);
    final isExempted = isReservedName && isAllowedUser;

    final conflictingName = await nameTracker.accept(name);
    if (conflictingName != null && !isExempted) {
      final visible = await isPackageVisible(conflictingName);
      if (visible) {
        throw PackageRejectedException.similarToActive(
          name,
          conflictingName,
          urls.pkgPageUrl(conflictingName, includeHost: true),
        );
      } else {
        throw PackageRejectedException.similarToModerated(
          name,
          conflictingName,
        );
      }
    }

    // Apply name verification for new packages.
    final isCurrentlyVisible = await isPackageVisible(name);
    if (!isCurrentlyVisible) {
      final newNameIssues = validateNewPackageName(name).toList();
      if (newNameIssues.isNotEmpty) {
        throw PackageRejectedException(newNameIssues.first.message);
      }

      // reserved package names for the Dart team or allowlisted users
      if (isReservedName && !isAllowedUser) {
        throw PackageRejectedException.nameReserved(name);
      }
    }
  }

  /// Stores the uploaded archive (and its attestation, if any) in the
  /// canonical bucket and creates the Datastore entities of the new version.
  ///
  /// [attestationObjectName] is the object in the incoming bucket that holds
  /// the attestation uploaded for the archive, or `null` when the archive was
  /// published without one.
  Future<(PackageVersion, List<String>)> _performTarballUpload({
    required _UploadEntities entities,
    required AuthenticatedAgent agent,
    required PackageSummary archive,
    required String objectName,
    required bool hasCanonicalArchiveObject,
    required String? attestationObjectName,
  }) async {
    final sw = Stopwatch()..start();
    final uploadMessages = <String>[];
    // messages that are sent in the email but not returned as upload messages to the pub client
    final newVersion = entities.packageVersion;
    final [currentDartSdk, currentFlutterSdk] = await Future.wait([
      getCachedDartSdkVersion(lastKnownStable: toolStableDartSdkVersion),
      getCachedFlutterSdkVersion(lastKnownStable: toolStableFlutterSdkVersion),
    ]);
    final existingPackage = await lookupPackage(newVersion.package);
    final isNew = existingPackage == null;
    // check authorizations before the transaction
    await _requireUploadAuthorization(
      agent,
      existingPackage,
      newVersion.version!,
      hasAttestation: newVersion.provenance != null,
    );

    // query admin notification emails before the transaction
    List<String> uploaderEmails;
    if (existingPackage == null) {
      if (agent is AuthenticatedUser) {
        uploaderEmails = [agent.email!];
      } else {
        // won't happen as upload authorization check throws earlier
        uploaderEmails = [];
      }
    } else {
      uploaderEmails = await _listAdminNotificationEmailsForPackage(
        existingPackage.name!,
        existingPackage.publisherId,
      );
    }
    if (uploaderEmails.isEmpty) {
      // should not happen
      throw AssertionError(
        'Package "${newVersion.package}" has no admin email to notify.',
      );
    }
    // check rate limits before the transaction
    await verifyPackageUploadRateLimit(
      agent: agent,
      package: newVersion.package,
      isNew: isNew,
    );
    Package? package;
    final existingVersions = await db
        .query<PackageVersion>(ancestorKey: newVersion.packageKey!)
        .run()
        .toList();

    final changelogExcerpt = _createChangelogExcerpt(
      versionKey: newVersion.qualifiedVersionKey,
      changelogContent: entities.changelogAsset?.textContent,
    );

    // Add the new package to the repository by storing the tarball and
    // inserting metadata to datastore (which happens atomically).
    AuditLogRecord? packageCreatedRecord;
    AuditLogRecord? packagePublishedRecord;
    final tombstone = await lookupPackageTombstone(newVersion.package);
    final (pv, outgoingEmail) = await withRetryTransaction(db, (tx) async {
      _logger.info('Starting datastore transaction.');

      final tuple = (await tx.lookup([newVersion.key, newVersion.packageKey!]));
      final version = tuple[0] as PackageVersion?;
      package = tuple[1] as Package?;

      if (tombstone != null) {
        throw PackageRejectedException.nameReserved(newVersion.package);
      }

      // If the version already exists, we fail.
      if (version != null) {
        _logger.info(
          'Version ${version.version} of package '
          '${version.package} already exists, rolling transaction back.',
        );
        throw PackageRejectedException.versionExists(
          version.package,
          version.version!,
        );
      }

      // If the package does not exist, then we create a new package.
      if (package == null) {
        _logger.info('New package uploaded. [new-package-uploaded]');
        package = Package.fromVersion(newVersion);
      }

      final maxVersionCount =
          maxVersionsPerPackageOverrides[package!.name] ??
          maxVersionsPerPackage;
      final remainingVersionCount = maxVersionCount - package!.versionCount;
      if (remainingVersionCount <= 0) {
        throw PackageRejectedException.maxVersionCountReached(
          newVersion.package,
          maxVersionCount,
        );
      }
      if (remainingVersionCount <= 100) {
        // We need to decrease the remaining version count as the newly uploaded
        // version is not yet in it.
        final limitAfterUpload = remainingVersionCount - 1;
        final s = limitAfterUpload == 1 ? '' : 's';
        uploadMessages.add(
          'The package "${package!.name!}" has $limitAfterUpload version$s left '
          'before reaching the limit of $maxVersionCount. '
          'Please contact support@pub.dev',
        );
      }

      if (package!.deletedVersions != null &&
          package!.deletedVersions!.contains(newVersion.version!)) {
        throw PackageRejectedException.versionDeleted(
          package!.name!,
          newVersion.version!,
        );
      }

      // Store the publisher of the package at the time of the upload.
      newVersion.publisherId = package!.publisherId;

      // Keep the latest version in the package object up-to-date.
      package!.updateVersions(
        [...existingVersions, newVersion],
        dartSdkVersion: currentDartSdk.semanticVersion,
        flutterSdkVersion: currentFlutterSdk.semanticVersion,
      );
      package!.updated = clock.now().toUtc();

      // update automated publisher identifiers if this is the first time they have been used
      _updatePackageAutomatedPublishingLock(package!, agent);

      _logger.info(
        'Trying to upload tarball for ${package!.name} version ${newVersion.version} to cloud storage.',
      );
      if (!hasCanonicalArchiveObject) {
        // Copy archive to canonical bucket.
        await copyFromTempToCanonicalBucket(
          sourceAbsoluteObjectName: _incomingBucket.absoluteObjectName(
            objectName,
          ),
          package: newVersion.package,
          version: newVersion.version!,
        );
      }
      if (attestationObjectName != null) {
        // The attestation is uploaded alongside the archive, not extracted
        // from it, so it is canonical data too: keep it next to the archive.
        // The copy is repeated even if the archive was already present from an
        // earlier attempt of this very upload, it is for the same archive.
        await _storage.copyObjectWithRetry(
          _incomingBucket.absoluteObjectName(attestationObjectName),
          _canonicalBucket.absoluteObjectName(
            canonicalAttestationObjectName(
              newVersion.package,
              newVersion.version!,
            ),
          ),
        );
      }

      final ghPayload = agent is AuthenticatedGitHubAction
          ? agent.payload
          : null;
      final email = createPackageUploadedEmail(
        packageName: newVersion.package,
        packageVersion: newVersion.version!,
        displayId: agent.displayId,
        authorizedUploaders: uploaderEmails
            .map((email) => EmailAddress(email))
            .toList(),
        uploadMessages: uploadMessages,
        changelogExcerpt: changelogExcerpt,
        githubRepository: ghPayload?.repository,
        githubCommitSha: ghPayload?.sha,
        githubRunId: ghPayload?.runId,
        githubRef: ghPayload?.ref,
        githubRefType: ghPayload?.refType,
        githubActor: ghPayload?.actor,
      );
      final outgoingEmail = emailBackend.prepareEntity(email);

      if (isNew) {
        packageCreatedRecord = AuditLogRecord.packageCreated(
          uploader: agent,
          package: newVersion.package,
          created: newVersion.created!,
          publisherId: package!.publisherId,
        );
      }
      packagePublishedRecord = AuditLogRecord.packagePublished(
        uploader: agent,
        package: newVersion.package,
        version: newVersion.version!,
        created: newVersion.created!,
        publisherId: package!.publisherId,
      );

      final inserts = <Model>[
        package!,
        newVersion,
        entities.packageVersionInfo,
        ...entities.assets,
        if (activeConfiguration.isPublishedEmailNotificationEnabled)
          outgoingEmail,
        if (packageCreatedRecord != null) packageCreatedRecord!,
        packagePublishedRecord!,
      ];

      _logger.info('Trying to commit datastore changes.');
      tx.queueMutations(inserts: inserts);
      return (newVersion, outgoingEmail);
    });
    if (packageCreatedRecord != null) {
      await auditBackend.migrateToSql(packageCreatedRecord!);
    }
    if (packagePublishedRecord != null) {
      await auditBackend.migrateToSql(packagePublishedRecord!);
    }
    if (isNew) {
      // TODO: merge this into the upload transaction after everything is
      //       migrated to SQL.
      await deleteReservedPackage(newVersion.package);
    }
    await mirrorPackageToSql(
      package!,
      versions: [newVersion],
      assets: entities.assets,
    );
    await emailBackend.migrateToSql(outgoingEmail);
    _logger.info('Upload successful. [package-uploaded]');
    _logger.info('Upload transaction completed in ${sw.elapsed}.');
    sw.reset();

    _logger.info('Invalidating cache for package ${newVersion.package}.');
    triggerPackagePostUpdates(newVersion.package, taskUpdateDependents: true);

    // Let's not block the upload response on these post-upload tasks.
    // The operations should either be non-critical, or should be retried
    // automatically.
    asyncQueue.addAsyncFn(
      () => _postUploadTasks(package, newVersion, outgoingEmail),
    );
    if (isNew && agent is AuthenticatedUser) {
      asyncQueue.addAsyncFn(
        () => cache.userUploaderOfPackages(agent.userId).purge(),
      );
    }

    _logger.info('Post-upload tasks completed in ${sw.elapsed}.');
    return (pv, uploadMessages);
  }

  String? _createChangelogExcerpt({
    required QualifiedVersionKey versionKey,
    required String? changelogContent,
  }) {
    if (changelogContent == null) {
      return null;
    }
    try {
      final parsed = ChangelogParser().parseMarkdownText(changelogContent);
      final version = parsed.releases.firstWhereOrNull(
        (r) => r.version == versionKey.version,
      );
      if (version == null) {
        return null;
      }
      final text = version.content.asMarkdownText;

      /// Limit the changelog to 10 lines, 75 characters each:
      final lines = text.split('\n');
      final excerpt = lines
          .map((line) => line.trim())
          // filter empty or decorative lines to maximalize usefulness
          .where(
            (line) =>
                line.isNotEmpty &&
                line != '-' && // empty list item
                line != '1.' && // empty list item
                !line.startsWith('```') && // also removes the need to escape it
                !line.startsWith('---'),
          )
          .take(10)
          .map(
            (line) => line.length < 76 ? line : '${line.substring(0, 70)}[...]',
          )
          .join('\n');
      return excerpt;
    } catch (e, st) {
      _logger.pubNoticeShout(
        'changelog-parse-error',
        'Unable to parse changelog for $versionKey',
        e,
        st,
      );
      return null;
    }
  }

  /// The post-upload tasks are not critical and could fail without any impact on
  /// the uploaded package version. Important operations (e.g. email sending) are
  /// retried periodically, others (e.g. triggering re-analysis of dependent
  /// packages) are only nice to have.
  Future<void> _postUploadTasks(
    Package? package,
    PackageVersion newVersion,
    OutgoingEmail outgoingEmail,
  ) async {
    try {
      await Future.wait([
        if (activeConfiguration.isPublishedEmailNotificationEnabled)
          emailBackend.trySendOutgoingEmail(outgoingEmail),
        apiExporter.synchronizeAllPackagesAtomFeed(),
      ]);
    } catch (e, st) {
      final v = newVersion.qualifiedVersionKey;
      _logger.severe('Error post-processing package upload $v', e, st);
    }
  }

  /// Throws a [ResponseException] if [agent] is **not** authorized to upload package.
  ///
  /// If [package] is null, this is an attempt to publish a new package, not a new version to an existing package.
  /// If [package] is not null, this is an attempt to publish [newVersion] of existing package.
  Future<void> _requireUploadAuthorization(
    AuthenticatedAgent agent,
    Package? package,
    String newVersion, {
    bool hasAttestation = false,
  }) async {
    // new package
    if (package == null) {
      if (agent is AuthenticatedUser) {
        return;
      }
      throw PackageRejectedException.onlyUsersAreAllowedToUploadNewPackages();
    }

    // existing package
    if (package.isNotVisible) {
      throw PackageRejectedException.isBlocked();
    }
    final isAttestationRequired =
        package.publishingConfig?.attestationConfig?.isRequired ?? false;
    if (isAttestationRequired && !hasAttestation) {
      throw AuthorizationException.attestationRequired(package.name!);
    }
    if (agent is AuthenticatedUser &&
        await packageBackend.isPackageAdmin(package, agent.user.userId)) {
      final isEnabled =
          package.publishingConfig?.manualConfig?.isEnabled ?? true;
      if (!isEnabled) {
        throw AuthorizationException.manualPublishingDisabled(package.name!);
      }
      return;
    }
    if (agent is AuthenticatedGitHubAction) {
      await _checkGitHubActionAllowed(agent, package, newVersion);
      return;
    }
    if (agent is AuthenticatedGcpServiceAccount) {
      await _checkServiceAccountAllowed(agent, package, newVersion);
      return;
    }

    _logger.info(
      'User ${agent.agentId} (${agent.displayId}) '
      'is not an uploader for package ${package.name}, rolling transaction back.',
    );
    throw AuthorizationException.userCannotUploadNewVersion(
      agent.displayId,
      package.name!,
    );
  }

  Future<void> _checkGitHubActionAllowed(
    AuthenticatedGitHubAction agent,
    Package package,
    String newVersion,
  ) async {
    final githubConfig = package.publishingConfig?.githubConfig;
    final githubLock = package.publishingConfig?.githubLock;

    if (githubConfig?.isEnabled != true) {
      throw AuthorizationException.githubActionIssue(
        'publishing from github is not enabled',
      );
    }

    // verify that fields are configured
    final repository = githubConfig!.repository;
    if (repository == null || repository.isEmpty) {
      throw AssertionError('Missing or empty repository.');
    }
    final requireEnvironment = githubConfig.requireEnvironment;
    final environment = githubConfig.environment;
    if (requireEnvironment && (environment == null || environment.isEmpty)) {
      throw AssertionError('Missing or empty environment.');
    }

    // Repository must match the action's repository.
    if (repository != agent.payload.repository) {
      throw AuthorizationException.githubActionIssue(
        'publishing is not enabled for the "${agent.payload.repository}" repository, it may be enabled for another repository',
      );
    }

    final eventName = agent.payload.eventName;
    if (eventName == 'push' && !githubConfig.isPushEventEnabled) {
      throw AuthorizationException.githubActionIssue(
        'publishing is not allowed from "push" events',
      );
    }
    if (eventName == 'workflow_dispatch' &&
        !githubConfig.isWorkflowDispatchEventEnabled) {
      throw AuthorizationException.githubActionIssue(
        'publishing is not allowed from "workflow_dispath" events',
      );
    }
    if (eventName != 'push' && eventName != 'workflow_dispatch') {
      throw AuthorizationException.githubActionIssue(
        'publishing is only allowed from "push" or "workflow_dispatch" events, this token originates from a "${agent.payload.eventName}" event',
      );
    }

    if (agent.payload.refType != 'tag') {
      throw AuthorizationException.githubActionIssue(
        'publishing is only allowed from "tag" refType, this token has "${agent.payload.refType}" refType',
      );
    }
    verifyTagPatternWithRef(
      tagPattern: githubConfig.tagPattern ?? '',
      ref: agent.payload.ref,
      newVersion: newVersion,
    );

    // When environment is configured, it must match the action's environment.
    if (requireEnvironment && environment != agent.payload.environment) {
      throw AuthorizationException.githubActionIssue(
        'publishing is configured to only be allowed from actions with an environment, '
        'this token originates from an action running in environment "${agent.payload.environment}" '
        'for which publishing is not allowed',
      );
    }

    if (githubLock != null) {
      final lockMatches =
          githubLock.repositoryId == agent.payload.repositoryId &&
          githubLock.repositoryOwnerId == agent.payload.repositoryOwnerId;
      if (!lockMatches) {
        _logger.info(
          'Disabled automated publishing using GitHub Actions for package:${package.name} because account identifier changed.',
        );
        final updated = await withRetryTransaction(db, (tx) async {
          final p = await tx.lookupValue<Package>(package.key);
          p.publishingConfig!.githubConfig!.isEnabled = false;
          p.updated = clock.now().toUtc();
          tx.insert(p);
          return p;
        });
        await mirrorPackageToSql(updated);
        throw AuthorizationException.githubActionIssue(
          'GitHub repository identifiers changed, disabling automated publishing',
        );
      }
    }
  }

  Future<void> _checkServiceAccountAllowed(
    AuthenticatedGcpServiceAccount agent,
    Package package,
    String newVersion,
  ) async {
    final gcpConfig = package.publishingConfig?.gcpConfig;
    final gcpLock = package.publishingConfig?.gcpLock;
    if (gcpConfig?.isEnabled != true) {
      throw AuthorizationException.serviceAccountPublishingIssue(
        'publishing with service account is not enabled',
      );
    }

    // verify that fields are configured
    final serviceAccountEmail = gcpConfig!.serviceAccountEmail;
    if (serviceAccountEmail == null || serviceAccountEmail.isEmpty) {
      throw AssertionError('Missing or empty serviceAccountEmail.');
    }

    // the service account email must be set and matching the agent's email.
    if (serviceAccountEmail != agent.payload.email) {
      throw AuthorizationException.serviceAccountPublishingIssue(
        'publishing is not enabled for the "${agent.payload.email}" service account',
      );
    }

    if (gcpLock != null) {
      final lockMatches = gcpLock.oauthUserId == agent.payload.sub;
      if (!lockMatches) {
        _logger.info(
          'Disabled automated publishing using GCP service account for package:${package.name} because account identifier changed.',
        );
        final updated = await withRetryTransaction(db, (tx) async {
          final p = await tx.lookupValue<Package>(package.key);
          p.publishingConfig!.gcpConfig!.isEnabled = false;
          p.updated = clock.now().toUtc();
          tx.insert(p);
          return p;
        });
        await mirrorPackageToSql(updated);
        throw AuthorizationException.githubActionIssue(
          'Google Cloud Service account identifiers changed, disabling automated publishing',
        );
      }
    }
  }

  /// List the admin emails that need to be notified when a package has a
  /// significant event (e.g. new version is uploaded).
  ///
  /// - Returns either the uploader emails of the publisher's admin member emails.
  ///   Throws exception if the list is empty, we should be able to notify somebody.
  Future<List<String>> _listAdminNotificationEmailsForPackage(
    String packageName,
    String? publisherId,
  ) async {
    final emails = publisherId == null
        ? await accountBackend.getEmailsOfUserIds(
            await lookupPackageUploaders(packageName),
          )
        : await publisherBackend.getAdminMemberEmails(publisherId);
    final existingEmails = emails.nonNulls.toList();
    if (existingEmails.isEmpty) {
      // should not happen
      throw AssertionError(
        'Package "$packageName" has no admin email to notify.',
      );
    }
    return existingEmails;
  }

  // Uploaders support.

  Future<account_api.InviteStatus> inviteUploader(
    String packageName,
    api.InviteUploaderRequest invite,
  ) async {
    InvalidInputException.checkNotNull(invite.email, 'email');
    final uploaderEmail = invite.email.toLowerCase();
    final authenticatedUser = await requireAuthenticatedWebUser();
    final user = authenticatedUser.user;
    final package = await lookupPackageRow(packageName);
    if (package == null) {
      throw NotFoundException.resource(packageName);
    }
    if (!await isPackageRowAdmin(package, user.userId)) {
      throw AuthorizationException.userCannotChangeUploaders(packageName);
    }
    // Don't send invites for publisher-owned packages.
    if (package.publisherId != null) {
      throw OperationForbiddenException.publisherOwnedPackageNoUploader(
        packageName,
        package.publisherId!,
      );
    }

    InvalidInputException.check(
      isValidEmail(uploaderEmail),
      'Not a valid email: `$uploaderEmail`.',
    );

    final uploaderUsers = await accountBackend.lookupUsersById(
      await lookupPackageUploaders(packageName),
    );
    final isNotUploaderYet = !uploaderUsers.any(
      (u) => u!.email == uploaderEmail,
    );
    InvalidInputException.check(
      isNotUploaderYet,
      '`$uploaderEmail` is already an uploader.',
    );

    final status = await consentBackend.invitePackageUploader(
      agent: authenticatedUser,
      packageName: packageName,
      uploaderEmail: uploaderEmail,
    );

    return account_api.InviteStatus(
      emailSent: status.emailSent,
      nextNotification: status.nextNotification,
    );
  }

  Future<void> confirmUploader(
    String packageName,
    String uploaderUserId,
    String? uploaderEmail, {
    required String consentRequestFromAgent,
  }) async {
    AuditLogRecord? auditLogRecord;
    Package? updatedPackage;
    await withRetryTransaction<void>(db, (tx) async {
      final packageKey = db.emptyKey.append(Package, id: packageName);
      final package = (await tx.lookup([packageKey])).first as Package;

      if (consentRequestFromAgent != KnownAgents.pubSupport) {
        await _validatePackageUploader(
          packageName,
          package,
          consentRequestFromAgent,
        );
      }
      if (package.containsUploader(uploaderUserId)) {
        // The requested uploaderEmail is already part of the uploaders.
        return;
      }

      // Add [uploaderEmail] to uploaders and commit.
      package.addUploader(uploaderUserId);
      package.updated = clock.now().toUtc();

      tx.insert(package);
      updatedPackage = package;
      auditLogRecord = await AuditLogRecord.uploaderInviteAccepted(
        userId: uploaderUserId,
        userEmail: uploaderEmail,
        package: packageName,
      );
      tx.insert(auditLogRecord!);
      return;
    });
    if (auditLogRecord != null) {
      await auditBackend.migrateToSql(auditLogRecord!);
    }
    if (updatedPackage != null) {
      await mirrorPackageToSql(updatedPackage!);
    }
    await purgeAccountCache(userId: uploaderUserId);
    triggerPackagePostUpdates(
      packageName,
      skipReanalysis: true,
      skipExport: true,
    );
  }

  Future<void> _validatePackageUploader(
    String packageName,
    Package? package,
    String userId,
  ) async {
    // Fail if package doesn't exist.
    if (package == null) {
      throw NotFoundException.resource(packageName);
    }

    // Fail if calling user doesn't have permission to change uploaders.
    if (!await packageBackend.isPackageAdmin(package, userId)) {
      throw AuthorizationException.userCannotChangeUploaders(package.name!);
    }
  }

  Future<api.SuccessMessage> removeUploader(
    String packageName,
    String uploaderEmail,
  ) async {
    uploaderEmail = uploaderEmail.toLowerCase();
    final authenticatedUser = await requireAuthenticatedWebUser();
    final user = authenticatedUser.user;
    AuditLogRecord? auditLogRecord;
    Package? updatedPackage;
    final uploaderUserId = await withRetryTransaction(db, (tx) async {
      final packageKey = db.emptyKey.append(Package, id: packageName);
      final package = await tx.lookupOrNull<Package>(packageKey);
      if (package == null) {
        throw NotFoundException.resource('package: $packageName');
      }

      await _validatePackageUploader(packageName, package, user.userId);

      // Fail if the uploader we want to remove does not exist.
      final uploadersWithEmail = <String>[];
      for (final id in package.uploaders!) {
        final email = await accountBackend.getEmailOfUserId(id);
        if (email == uploaderEmail) uploadersWithEmail.add(id);
      }
      if (uploadersWithEmail.isEmpty) {
        throw NotFoundException.resource('uploader: $uploaderEmail');
      }
      if (uploadersWithEmail.length > 1) {
        throw NotAcceptableException(
          'Multiple uploaders with email: $uploaderEmail',
        );
      }
      final uploaderId = uploadersWithEmail.single;

      // We cannot have 0 uploaders, if we would remove the last one, we
      // fail with an error.
      if (package.uploaderCount <= 1) {
        throw OperationForbiddenException.lastUploaderRemoveError();
      }

      // At the moment we don't validate whether the other email addresses
      // are able to authenticate. To prevent accidentally losing the control
      // of a package, we don't allow self-removal.
      if (user.email == uploaderEmail || user.userId == uploaderId) {
        throw OperationForbiddenException.selfRemovalNotAllowed();
      }

      // Remove the uploader from the list.
      package.removeUploader(uploaderId);
      package.updated = clock.now().toUtc();

      tx.insert(package);
      updatedPackage = package;
      auditLogRecord = await AuditLogRecord.uploaderRemoved(
        agent: authenticatedUser,
        package: packageName,
        uploaderUserId: uploaderId,
        uploaderUserEmail: uploaderEmail,
      );
      tx.insert(auditLogRecord!);
      return uploaderId;
    });
    if (auditLogRecord != null) {
      await auditBackend.migrateToSql(auditLogRecord!);
    }
    if (updatedPackage != null) {
      await mirrorPackageToSql(updatedPackage!);
    }
    await purgeAccountCache(userId: uploaderUserId);
    triggerPackagePostUpdates(
      packageName,
      skipReanalysis: true,
      skipExport: true,
    );
    return api.SuccessMessage(
      success: api.Message(
        message:
            '$uploaderEmail has been removed as an uploader for this package.',
      ),
    );
  }

  Future<UploadRestrictionStatus> getUploadRestrictionStatus() async {
    final value =
        await secretBackend.lookup(
          SecretKey.uploadRestriction,
          maxAge: Duration(minutes: 5),
        ) ??
        '';
    switch (value) {
      case 'no-uploads':
        return UploadRestrictionStatus.noUploads;
      case 'only-updates':
        return UploadRestrictionStatus.onlyUpdates;
      case '':
      case '-':
      case 'no-restriction':
        return UploadRestrictionStatus.noRestriction;
    }
    // safe fallback on enabling uploads
    _logger.warning('Unknown upload restriction status: $value');
    return UploadRestrictionStatus.noRestriction;
  }

  /// Deletes the tarball of a [package] in the given [version] permanently from
  /// the canonical bucket, together with its attestation (if any).
  Future<void> removePackageTarball(String package, String version) async {
    await _canonicalBucket.deleteWithRetry(tarballObjectName(package, version));
    await _canonicalBucket.deleteWithRetry(
      canonicalAttestationObjectName(package, version),
    );
  }

  void _updatePackageAutomatedPublishingLock(
    Package package,
    AuthenticatedAgent agent,
  ) {
    final current = package.publishingConfig;
    if (current == null) {
      if (agent is AuthenticatedGitHubAction ||
          agent is AuthenticatedGcpServiceAccount) {
        // This should be unreachable
        throw AssertionError('Authentication should never have been possible');
      }
      return;
    }
    if (agent is AuthenticatedGitHubAction && current.githubLock == null) {
      current.githubLock = GitHubPublishingLock(
        repositoryOwnerId: agent.payload.repositoryOwnerId,
        repositoryId: agent.payload.repositoryId,
      );
    } else if (agent is AuthenticatedGcpServiceAccount &&
        current.gcpLock == null) {
      current.gcpLock = GcpPublishingLock(oauthUserId: agent.payload.sub);
    }
  }

  /// Gets the object info of the archive file from the canonical bucket.
  Future<ObjectInfo?> getCanonicalBucketArchiveInfo(
    String package,
    String version,
  ) async {
    final objectName = tarballObjectName(package, version);
    return await _canonicalBucket.tryInfo(objectName);
  }

  /// Gets the object info of the attestation of [version] from the canonical
  /// bucket, or `null` if the version was published without an attestation.
  Future<ObjectInfo?> getCanonicalBucketAttestationInfo(
    String package,
    String version,
  ) async {
    return await _canonicalBucket.tryInfo(
      canonicalAttestationObjectName(package, version),
    );
  }

  /// Reads the attestation of [version] from the canonical bucket, or returns
  /// `null` if the version was published without an attestation.
  ///
  /// Note: this does not check the visibility of the package or the version,
  ///       callers that serve the content must do that.
  Future<List<int>?> readCanonicalBucketAttestation(
    String package,
    String version,
  ) async {
    final objectName = canonicalAttestationObjectName(package, version);
    if (await _canonicalBucket.tryInfo(objectName) == null) {
      return null;
    }
    return await _canonicalBucket.readAsBytes(
      objectName,
      maxSize: maxAttestationContentLength,
    );
  }

  /// Gets `gs:/<bucket>/<objectName>` for [package] and [version] in the
  /// canonical bucket.
  ///
  /// Returns the absolute objectName on the form created by
  /// [Bucket.absoluteObjectName].
  String getCanonicalBucketAbsoluteObjectName(String package, String version) =>
      _canonicalBucket.absoluteObjectName(tarballObjectName(package, version));

  /// Get a list of package names in the canonical bucket.
  Future<List<String>> listPackagesInCanonicalBucket() async {
    final items = await _canonicalBucket.listAllItemsWithRetry(
      prefix: 'packages/',
      delimiter: '-',
    );
    final packages = items
        .where((i) => i.isDirectory)
        .map((i) => i.name)
        .map((name) => name.substring(9).split('-').first)
        .toSet()
        .toList();
    return packages;
  }

  /// Get map from `version` to [SourceObjectInfo] for each version of [package] in
  /// canonical bucket.
  Future<Map<String, SourceObjectInfo>> listVersionsInCanonicalBucket(
    String package,
  ) async {
    return (await listVersionsAndAttestationsInCanonicalBucket(
      package,
    )).versions;
  }

  /// Get map from `version` to [SourceObjectInfo] for each version of [package]
  /// that has an attestation in the canonical bucket.
  Future<Map<String, SourceObjectInfo>> listAttestationsInCanonicalBucket(
    String package,
  ) async {
    return (await listVersionsAndAttestationsInCanonicalBucket(
      package,
    )).attestations;
  }

  /// Lists the archives and the attestations of [package] in the canonical
  /// bucket, each as a map from `version` to [SourceObjectInfo].
  ///
  /// The archive and the attestation of a version share the
  /// `packages/<package>-<version>` name prefix, so both come from a single
  /// listing and are told apart by their suffix.
  Future<
    ({
      Map<String, SourceObjectInfo> versions,
      Map<String, SourceObjectInfo> attestations,
    })
  >
  listVersionsAndAttestationsInCanonicalBucket(String package) async {
    final prefix = _tarballObjectNamePackagePrefix(package);
    final items = await _canonicalBucket.listAllItemsWithRetry(
      prefix: prefix,
      delimiter: '',
    );
    final versions = <String, SourceObjectInfo>{};
    final attestations = <String, SourceObjectInfo>{};
    for (final item in items.whereType<BucketObjectEntry>()) {
      final name = item.name;
      final info = SourceObjectInfo.fromObjectInfo(_canonicalBucket, item);
      if (name.endsWith(_attestationSuffix)) {
        final version = name.without(
          prefix: prefix,
          suffix: _attestationSuffix,
        );
        attestations[version] = info;
      } else if (name.endsWith(_tarballSuffix)) {
        final version = name.without(prefix: prefix, suffix: _tarballSuffix);
        versions[version] = info;
      } else {
        _logger.pubNoticeShout(
          'stray-file',
          'Found stray file "$name" in the canonical bucket (ignoring it!)',
        );
      }
    }
    return (versions: versions, attestations: attestations);
  }

  /// Gets the object info of the archive file from the exported API bucket.
  Future<ObjectInfo?> getExportedArchiveInfo(
    String package,
    String version,
  ) async {
    final objectName = 'latest/api/archives/$package-$version.tar.gz';
    return await _exportedApiBucket.tryInfo(objectName);
  }

  /// Gets the object info of the attestation from the exported API bucket.
  Future<ObjectInfo?> getExportedAttestationInfo(
    String package,
    String version,
  ) async {
    final objectName =
        'latest/api/packages/$package/versions/$version/attestation';
    return await _exportedApiBucket.tryInfo(objectName);
  }

  /// Verifies the content of an archive in the canonical bucket.
  Future<ContentMatchStatus> matchArchiveContentInCanonical(
    String package,
    String version,
    File file,
  ) async {
    final objectName = tarballObjectName(package, version);
    final info = await _canonicalBucket.tryInfo(objectName);
    if (info == null) {
      return ContentMatchStatus.missing;
    }
    if (info.length != await file.length()) {
      return ContentMatchStatus.different;
    }
    final md5hash = (await file.openRead().transform(md5).single).bytes;
    if (!md5hash.byteToByteEquals(info.md5Hash)) {
      return ContentMatchStatus.different;
    }
    // Limit memory use while doing the byte-to-byte comparison by streaming it chunk-wise.
    var remainingLength = -1;
    await _canonicalBucket.readWithRetry(objectName, (input) async {
      final raf = await file.open();
      remainingLength = info.length;
      try {
        await for (final chunk in input) {
          if (chunk.isEmpty) continue;
          remainingLength -= chunk.length;
          if (remainingLength < 0) {
            return ContentMatchStatus.different;
          }
          // TODO: consider rewriting to fixed-length chunk comparison
          final fileChunk = await raf.read(chunk.length);
          if (!fileChunk.byteToByteEquals(chunk)) {
            return ContentMatchStatus.different;
          }
        }
      } finally {
        await raf.close();
      }
    });
    if (remainingLength != 0) {
      return ContentMatchStatus.different;
    }
    return ContentMatchStatus.same;
  }

  /// Copies the uploaded object from the temp bucket to the canonical bucket.
  Future<void> copyFromTempToCanonicalBucket({
    required String sourceAbsoluteObjectName,
    required String package,
    required String version,
  }) async {
    await _storage.copyObjectWithRetry(
      sourceAbsoluteObjectName,
      _canonicalBucket.absoluteObjectName(tarballObjectName(package, version)),
    );
  }
}

extension PackageVersionRowApiExt on PackageVersionRow {
  api.VersionInfo toApiVersionInfo() {
    final sha256 = this.sha256;
    final hasSha256 = sha256 != null && sha256.isNotEmpty;
    return api.VersionInfo(
      version: version,
      retracted: isRetracted ? true : null,
      pubspec: (pubspecJson.value as Map).cast<String, dynamic>(),
      archiveUrl: urls.pkgArchiveDownloadUrl(
        package,
        version,

        /// We should use the primary API URI here, because the generated URLs may
        /// end up in multiple cache, and it is critical that we always serve the
        /// content with the proper cached URLs.
        baseUri: activeConfiguration.primaryApiUri,
      ),
      archiveSha256: hasSha256 ? hex.encode(sha256) : null,
      published: createdAt,
      slsaLevel: slsaLevel,
    );
  }
}

enum UploadRestrictionStatus {
  /// Publication of new packages and new versions of existing packages is allowed.
  noRestriction,

  /// Publication of new packages is **not** allowed, new versions of existing packages is allowed.
  onlyUpdates,

  /// Publication of packages is **not** allowed.
  noUploads,
}

/// Loads [package], returns its [PackageRow] instance, and also checks if
/// [userId] is an admin of the package.
///
/// Throws [AuthorizationException] if the user is not an admin for the package.
Future<PackageRow> _requirePackageAdmin(String package, String userId) async {
  final p = await packageBackend.lookupPackageRow(package);
  if (p == null) {
    throw NotFoundException.resource('package "$package"');
  }
  if (!await packageBackend.isPackageRowAdmin(p, userId)) {
    throw AuthorizationException.userIsNotAdminForPackage(package);
  }
  return p;
}

api.PackagePublisherInfo _asPackagePublisherInfo(Package p) =>
    api.PackagePublisherInfo(publisherId: p.publisherId);

/// Purge [cache] entries for given [package] and also global page caches.
Future<void> purgePackageCache(String package) async {
  await Future.wait([
    cache.packageVisible(package).purge(),
    cache.packageData(package).purge(),
    cache.packageDataGz(package).purge(),
    cache.packageLatestVersion(package).purge(),
    cache.packageView(package).purge(),
    cache.packageAtomFeedXml(package).purge(),
    cache.uiPackagePage(package, null).purge(),
    cache.uiPackageChangelog(package, null).purge(),
    cache.uiPackageExample(package, null).purge(),
    cache.uiPackageInstall(package, null).purge(),
    cache.uiPackageScore(package, null).purge(),
    cache.uiPackageSecurity(package, null).purge(),
    cache.uiPackageVersions(package).purge(),
    cache.uiLandingPageContent().purge(),
    cache.allPackagesAtomFeedXml().purge(),
  ]);
}

/// Verifies the [tagPattern] before storing it on the automated publishing
/// settings object.
@visibleForTesting
void verifyTagPattern({required String tagPattern}) {
  final tagPatternParts = tagPattern.split('{{version}}');
  InvalidInputException.check(
    tagPatternParts.length == 2,
    'The `tagPattern` field must contain a single `{{version}}` part.',
  );
  InvalidInputException.check(
    tagPatternParts
        .where((e) => e.isNotEmpty)
        .every(_validGitHubVersionPattern.hasMatch),
    'The `tagPattern` field has invalid characters.',
  );
}

/// Verifies the user-settings [tagPattern] with the authentication-provided
/// [ref] value, and throws if the ref is not allowed or not recognized as
/// valid pattern.
@visibleForTesting
void verifyTagPatternWithRef({
  required String tagPattern,
  required String ref,
  required String newVersion,
}) {
  if (!tagPattern.contains('{{version}}')) {
    throw AssertionError(
      'Configured tag pattern does not include `{{version}}`',
    );
  }
  // NOTE: The `/` character is allowed inside the tag pattern because we are
  //       not splitting the `refs/tags/` prefix. A change of this parsing
  //       should specifically test the presence of `/`.
  final expectedRefStart = 'refs/tags/';
  if (!ref.startsWith(expectedRefStart)) {
    throw AuthorizationException.githubActionIssue(
      'publishing is only allowed from "refs/tags/*" ref, this token has "$ref" ref',
    );
  }
  final expectedTagValue = tagPattern.replaceFirst('{{version}}', newVersion);
  if (ref != 'refs/tags/$expectedTagValue') {
    // At this point we have concluded that the agent has push rights to the repository,
    // however, the tag pattern they have used is not the one we expect.
    //
    // By revealing the expected tag pattern, we are serving the users with better
    // error message, while not exposing much information to an assumed attacker.
    // With the current access level, an attacker would have access to past tags, and
    // figuring out the tag pattern from those should be straightforward anyway.
    throw AuthorizationException.githubActionIssue(
      'publishing is configured to only be allowed from actions with specific ref pattern, '
      'this token has "$ref" ref for which publishing is not allowed. '
      'Expected tag "$expectedTagValue". Check that the version in the tag matches the version in "pubspec.yaml"',
    );
  }
}

/// The status of an invite after being created or updated.
class InviteStatus {
  final String? urlNonce;
  final DateTime? nextNotification;

  InviteStatus({this.urlNonce, this.nextNotification});

  bool get isActive => urlNonce != null;

  bool get isDelayed => nextNotification != null;
}

/// Reads a tarball from a byte stream.
///
/// Completes with an error if the incoming stream has an error or if the size
/// exceeds [UploadSignerService.maxUploadSize].
Future _saveTarballToFS(Stream<List<int>> data, String filename) async {
  final sw = Stopwatch()..start();
  final targetFile = File(filename);

  // cleanup the leftover if previous attempt failed
  if (await targetFile.exists()) {
    await targetFile.delete();
  }
  late IOSink sink;
  try {
    sink = targetFile.openWrite();
    int receivedBytes = 0;
    await for (final chunk in data) {
      receivedBytes += chunk.length;
      if (receivedBytes <= UploadSignerService.maxUploadSize) {
        sink.add(chunk);
      } else {
        await sink.close();
        throw PackageRejectedException.archiveTooLarge(
          UploadSignerService.maxUploadSize,
        );
      }
    }
    await sink.flush();
  } catch (e, st) {
    _logger.warning('An error occurred while streaming tarball to FS.', e, st);
    rethrow;
  } finally {
    await sink.close();
  }
  _logger.info('Finished streaming tarball to FS (elapsed: ${sw.elapsed}).');
}

class _UploadEntities {
  final PackageVersion packageVersion;
  final PackageVersionInfo packageVersionInfo;
  final List<PackageVersionAsset> assets;

  _UploadEntities(this.packageVersion, this.packageVersionInfo, this.assets);

  late final changelogAsset = assets.firstWhereOrNull(
    (e) => e.kind == AssetKind.changelog,
  );
}

class DerivedPackageVersionEntities {
  final PackageVersionInfo packageVersionInfo;
  final List<PackageVersionAsset> assets;

  DerivedPackageVersionEntities(this.packageVersionInfo, this.assets);
}

/// Creates entities from [archive] summary.
///
/// [provenance] is the verified build provenance of the archive, if it was
/// published with an attestation.
Future<_UploadEntities> _createUploadEntities(
  DatastoreDB db,
  AuthenticatedAgent agent,
  PackageSummary archive, {
  required List<int> sha256Hash,
  required VersionProvenance? provenance,
}) async {
  final pubspec = Pubspec.fromYaml(archive.pubspecContent!);
  final packageKey = db.emptyKey.append(Package, id: pubspec.name);
  final versionString = canonicalizeVersion(pubspec.nonCanonicalVersion);

  final version = PackageVersion.init()
    ..id = versionString
    ..parentKey = packageKey
    ..version = versionString
    ..packageKey = packageKey
    ..created = clock.now().toUtc()
    ..pubspec = pubspec
    ..libraries = archive.libraries
    ..uploader = agent.agentId
    ..sha256 = sha256Hash
    ..provenance = provenance
    // A verified build provenance from a trusted builder on a hosted runner
    // is SLSA Build Level 2.
    ..slsaLevel = provenance != null ? 2 : null;

  final derived = derivePackageVersionEntities(
    archive: archive,
    versionCreated: version.created!,
  );

  // TODO: verify if assets sizes are within the transaction limit (10 MB)
  return _UploadEntities(version, derived.packageVersionInfo, derived.assets);
}

/// Creates new Datastore entities from the actual extraction of package [archive].
DerivedPackageVersionEntities derivePackageVersionEntities({
  required PackageSummary archive,
  required DateTime versionCreated,
}) {
  final pubspec = Pubspec.fromYaml(archive.pubspecContent!);
  final key = QualifiedVersionKey(
    package: pubspec.name,
    version: pubspec.canonicalVersion,
  );

  String? capContent(String? text) {
    if (text == null) return text;
    if (text.length < maxAssetContentLength) return text;
    return text.substring(0, maxAssetContentLength);
  }

  final assets = <PackageVersionAsset>[
    PackageVersionAsset.init(
      package: key.package,
      version: key.version,
      kind: AssetKind.pubspec,
      versionCreated: versionCreated,
      path: 'pubspec.yaml',
      textContent: capContent(archive.pubspecContent),
    ),
    if (archive.readmePath != null)
      PackageVersionAsset.init(
        package: key.package,
        version: key.version,
        kind: AssetKind.readme,
        versionCreated: versionCreated,
        path: archive.readmePath,
        textContent: capContent(archive.readmeContent),
      ),
    if (archive.changelogPath != null)
      PackageVersionAsset.init(
        package: key.package,
        version: key.version,
        kind: AssetKind.changelog,
        versionCreated: versionCreated,
        path: archive.changelogPath,
        textContent: capContent(archive.changelogContent),
      ),
    if (archive.examplePath != null)
      PackageVersionAsset.init(
        package: key.package,
        version: key.version,
        kind: AssetKind.example,
        versionCreated: versionCreated,
        path: archive.examplePath,
        textContent: capContent(archive.exampleContent),
      ),
    if (archive.licensePath != null)
      PackageVersionAsset.init(
        package: key.package,
        version: key.version,
        kind: AssetKind.license,
        versionCreated: versionCreated,
        path: archive.licensePath,
        textContent: capContent(archive.licenseContent),
      ),
  ];

  final versionInfo = PackageVersionInfo()
    ..initFromKey(key)
    ..versionCreated = versionCreated
    ..updated = clock.now().toUtc()
    ..libraries = archive.libraries
    ..libraryCount = archive.libraries!.length
    ..assets = assets.map((a) => a.kind!).toList()
    ..assetCount = assets.length;

  return DerivedPackageVersionEntities(versionInfo, assets);
}

/// The GCS object name of an temporary object [guid] - excluding leading '/'.
@visibleForTesting
String tmpObjectName(String guid) => 'tmp/$guid';

/// The GCS object name of the attestation uploaded for the temporary object
/// [guid] - excluding leading '/'.
@visibleForTesting
String tmpAttestationObjectName(String guid) => 'tmp/$guid.attestation.json';

/// Verify that the [package] and the optional [version] parameter looks as acceptable input.
void checkPackageVersionParams(String package, [String? version]) {
  InvalidInputException.checkPackageName(package);
  if (version != null) {
    InvalidInputException.check(version.trim() == version, 'Invalid version.');
    InvalidInputException.checkStringLength(
      version,
      'version',
      minimum: 1,
      maximum: maxPackageVersionLength,
    );
    if (version != 'latest') {
      InvalidInputException.checkSemanticVersion(version);
    }
  }
}

extension PackageTransactionWrapperExt on TransactionWrapper {
  _PackageTransactionDataAcccess get packages =>
      _PackageTransactionDataAcccess(this);

  _VersionTransactionDataAcccess get versions =>
      _VersionTransactionDataAcccess(this);
}

class _PackageTransactionDataAcccess {
  final TransactionWrapper _tx;

  _PackageTransactionDataAcccess(this._tx);

  Future<Package?> lookupOrNull(String name) async {
    final pkgKey = _tx.emptyKey.append(Package, id: name);
    return await _tx.lookupOrNull<Package>(pkgKey);
  }
}

class _VersionTransactionDataAcccess {
  final TransactionWrapper _tx;

  _VersionTransactionDataAcccess(this._tx);

  Future<List<PackageVersion>> listVersionsOfPackage(String name) async {
    final pkgKey = _tx.emptyKey.append(Package, id: name);
    return await _tx.query<PackageVersion>(pkgKey).run().toList();
  }
}

/// Triggers post-update event processing after a [Package] object is part of
/// a transaction.
///
/// Returns a record with an optionally awaitable [Future] in case the caller needs to
/// wait for the updates before yielding its response.
({Future future}) triggerPackagePostUpdates(
  String package, {

  /// Skip trigger a new analysis on the package.
  bool skipReanalysis = false,

  /// Skip triggering a new export to the CDN bucket.
  bool skipExport = false,

  /// Skip only the archive-related exports to the CDN bucket.
  bool skipArchiveExport = false,

  /// Pass the force-deletion flag to the package export operation.
  bool exportForceDelete = false,

  /// Pass the update-dependents flag to the task update operation.
  bool taskUpdateDependents = false,
}) {
  Future add(Future Function() fn) {
    return asyncQueue.addAsyncFn(fn).future;
  }

  final futures = [
    add(() => purgePackageCache(package)),
    if (!skipExport)
      add(
        () => apiExporter.synchronizePackage(
          package,
          forceDelete: exportForceDelete,
          skipArchives: skipArchiveExport,
        ),
      ),
    if (!skipReanalysis)
      add(
        () => taskBackend.trackPackage(
          package,
          updateDependents: taskUpdateDependents,
          refreshVersionsCache: true,
        ),
      ),
  ];

  return (future: Future.wait(futures));
}

/// Removes NUL characters from the strings (including map keys) of a
/// JSON-compatible [value].
Object? _stripNul(Object? value) {
  return switch (value) {
    String() => value.replaceAll('\u0000', ''),
    List() => value.map(_stripNul).toList(),
    Map() => value.map((k, v) => MapEntry(_stripNul(k), _stripNul(v))),
    _ => value,
  };
}

/// The GCS object name of a tarball object - excluding leading '/'.
@visibleForTesting
String tarballObjectName(String package, String version) =>
    '${_tarballObjectNamePackagePrefix(package)}$version$_tarballSuffix';

/// The GCS object name of the attestation of a tarball object in the
/// canonical bucket - excluding leading '/'.
///
/// The name follows the Sigstore convention of naming the bundle after the
/// artifact it attests to: `packages/<package>-<version>.tar.gz.sigstore.json`.
@visibleForTesting
String canonicalAttestationObjectName(String package, String version) =>
    '${_tarballObjectNamePackagePrefix(package)}$version$_attestationSuffix';

/// The GCS object prefix of a tarball object for a given [package] - excluding leading '/'.
String _tarballObjectNamePackagePrefix(String package) => 'packages/$package-';

const _tarballSuffix = '.tar.gz';
const _attestationSuffix = '$_tarballSuffix.sigstore.json';

enum ContentMatchStatus { missing, different, same }

/// (isRetracted, isModerated, isAdminDeleted) of a version row.
typedef _VersionFlags = (bool, bool, bool);

const _versionFlagsEquality = MapEquality<String, _VersionFlags>();
