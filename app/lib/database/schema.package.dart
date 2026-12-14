// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

part of 'schema.dart';

/// A package: its ownership, state and pointers to the latest versions.
///
/// TODO: rename to `Package` after the SQL migration.
@PrimaryKey(['name'])
@ForeignKey(
  ['publisherId'],
  table: 'publishers',
  fields: ['publisherId'],
  name: 'publisher',
  as: 'packages',
  onDelete: .setNull,
  onUpdate: .cascade,
)
abstract final class PackageRow extends Row {
  String get name;

  @Index.field()
  DateTime get createdAt;

  /// The last modification of the row, updated on every change.
  @Index.field()
  DateTime get updatedAt;

  /// The publish time of the most recent version (including retracted ones).
  @Index.field()
  DateTime get lastVersionPublishedAt;

  /// The latest stable version (pre-release versions are deprioritized).
  String get latestVersion;

  DateTime? get latestPublishedAt;

  /// The latest version by semantic version order, including pre-releases.
  String? get latestPrereleaseVersion;

  DateTime? get latestPrereleasePublishedAt;

  /// The latest version that targets a not yet released SDK.
  String? get latestPreviewVersion;

  DateTime? get latestPreviewPublishedAt;

  /// The owner publisher (null, if the package does not have a publisher).
  @Index.field()
  String? get publisherId;

  /// The number of visible versions.
  int get versionsCount;

  /// The number of users who like the package.
  int get likesCount;

  bool get isDiscontinued;

  String? get replacedBy;

  bool get isUnlisted;

  bool get isModerated;

  DateTime? get moderatedAt;

  bool get isAdminDeleted;

  DateTime? get adminDeletedAt;

  /// Tags assigned by the owners or by the administrators.
  JsonValue get assignedTagsJson;

  /// Versions that were removed and must not be re-uploaded.
  JsonValue get deletedVersionsJson;

  /// The configuration for automated and manual publishing.
  JsonValue? get publishingConfigJson;

  /// The last time a security advisory affecting the package was synced.
  DateTime? get latestAdvisoryAt;
}

/// A user that is an uploader of a package.
@PrimaryKey(['package', 'userId'])
@ForeignKey(
  ['package'],
  table: 'packages',
  fields: ['name'],
  name: 'packageRow',
  as: 'uploaders',
  onDelete: .cascade,
  onUpdate: .cascade,
)
@ForeignKey(
  ['userId'],
  table: 'users',
  fields: ['userId'],
  name: 'userRow',
  as: 'uploadedPackages',
  onDelete: .cascade,
  onUpdate: .cascade,
)
@Index(name: 'userPackage', fields: ['userId', 'package'])
abstract final class PackageUploader extends Row {
  String get package;

  String get userId;
}

/// A published version of a package.
///
/// TODO: rename to `PackageVersion` after the SQL migration.
@PrimaryKey(['package', 'version'])
@ForeignKey(
  ['package'],
  table: 'packages',
  fields: ['name'],
  name: 'packageRow',
  as: 'versions',
  onDelete: .cascade,
  onUpdate: .cascade,
)
abstract final class PackageVersionRow extends Row {
  String get package;

  String get version;

  @Index.field()
  DateTime get createdAt;

  /// The SHA-256 hash of the canonical archive file.
  Uint8List? get sha256;

  JsonValue get pubspecJson;

  /// The public libraries of the version.
  JsonValue get librariesJson;

  /// The `User.userId` of the uploader, or a `service:` prefixed agent id.
  String get uploader;

  /// The publisher id at the time of the upload.
  String? get publisherId;

  bool get isRetracted;

  DateTime? get retractedAt;

  bool get isModerated;

  DateTime? get moderatedAt;

  bool get isAdminDeleted;

  DateTime? get adminDeletedAt;
}

extension PackageRowExt on PackageRow {
  bool get isVisible => !isModerated && !isAdminDeleted;
  bool get isNotVisible => !isVisible;

  bool get isIncludedInRobots {
    final now = clock.now();
    return isVisible &&
        !isDiscontinued &&
        !isUnlisted &&
        now.difference(createdAt) > robotsVisibilityMinAge &&
        now.difference(latestPublishedAt!) < robotsVisibilityMaxAge;
  }

  bool get isExcludedInRobots => !isIncludedInRobots;

  List<String> get assignedTags => (assignedTagsJson.value as List).cast();

  List<String> get deletedVersions =>
      (deletedVersionsJson.value as List).cast();

  bool isNewPackage() => isNewPackageCreatedAt(createdAt);

  PublishingConfig? get publishingConfig {
    final json = publishingConfigJson?.value;
    if (json == null) return null;
    return PublishingConfig.fromJson((json as Map).cast<String, dynamic>());
  }

  LatestReleases get latestReleases => LatestReleases.select(
    stable: latestVersion,
    stablePublished: latestPublishedAt!,
    prerelease: latestPrereleaseVersion,
    prereleasePublished: latestPrereleasePublishedAt,
    preview: latestPreviewVersion,
    previewPublished: latestPreviewPublishedAt,
  );

  Iterable<String> getTags() => computePackageTags(
    assignedTags: assignedTags,
    createdAt: createdAt,
    isDiscontinued: isDiscontinued,
    isUnlisted: isUnlisted,
    publisherId: publisherId,
  );
}

bool isNewPackageCreatedAt(DateTime createdAt) =>
    createdAt.difference(clock.now()).abs().inDays <= 30;

/// Shared by [PackageRow] and the Datastore `Package` entity.
// TODO: inline into PackageRowExt once the Datastore Package is removed.
Iterable<String> computePackageTags({
  required Iterable<String>? assignedTags,
  required DateTime createdAt,
  required bool isDiscontinued,
  required bool isUnlisted,
  required String? publisherId,
}) {
  return <String>{
    ...?assignedTags,
    if (isNewPackageCreatedAt(createdAt)) PackageTags.isRecent,
    if (isDiscontinued) ...[PackageTags.isDiscontinued, PackageTags.isUnlisted],
    if (isUnlisted) PackageTags.isUnlisted,
    if (publisherId != null) PackageTags.publisherTag(publisherId),
  };
}

/// Caches the parsed [Pubspec] per row instance.
final _pubspecCache = Expando<Pubspec>();

extension PackageVersionRowExt on PackageVersionRow {
  bool get isVisible => !isModerated && !isAdminDeleted;
  bool get isNotVisible => !isVisible;

  Pubspec get pubspec => _pubspecCache[this] ??= Pubspec.fromJson(
    (pubspecJson.value as Map).cast<String, dynamic>(),
  );

  Version get semanticVersion => Version.parse(version);

  List<String> get libraries => (librariesJson.value as List).cast<String>();

  bool get canBeRetracted =>
      !isRetracted &&
      createdAt.isAfter(clock.now().toUtc().subtract(const Duration(days: 7)));

  bool get canUndoRetracted =>
      isRetracted &&
      retractedAt != null &&
      retractedAt!.isAfter(
        clock.now().toUtc().subtract(const Duration(days: 7)),
      );

  QualifiedVersionKey get qualifiedVersionKey =>
      QualifiedVersionKey(package: package, version: version);

  Iterable<String> getTags() {
    final p = pubspec;
    final pluginForName = p.implementsFederatedPluginName;
    return <String>{
      if (p.supportsOnlyLegacySdk) ...[
        PackageVersionTags.isLegacy,
        PackageTags.isUnlisted,
      ],
      if (p.funding.isNotEmpty) PackageVersionTags.hasFundingLink,
      if (p.hasTopic) PackageVersionTags.hasTopic,
      if (pluginForName != null) ...[
        PackageVersionTags.hasImplementsFederatedPlugin,
        PackageVersionTags.implementsFederatedPlugin(pluginForName),
      ],
    };
  }

  String? get ellipsizedDescription {
    final description = pubspec.description;
    if (description == null) return null;
    if (description.length < 210) return description;
    return '${description.substring(0, 200)} [...]';
  }
}

/// An extracted asset (pubspec, readme, changelog, example, license) of a
/// package version archive.
///
/// TODO: rename to `PackageVersionAsset` after the SQL migration.
@PrimaryKey(['package', 'version', 'kind'])
@ForeignKey(
  ['package', 'version'],
  table: 'packageVersions',
  fields: ['package', 'version'],
  name: 'parent',
  as: 'assets',
  onDelete: .cascade,
  onUpdate: .cascade,
)
abstract final class PackageVersionAssetRow extends Row {
  String get package;

  String get version;

  /// One of the `AssetKind` values.
  String get kind;

  DateTime get updatedAt;

  String get path;

  String get textContent;
}

/// Entity representing a package that has been removed (moderated).
@PrimaryKey(['name'])
abstract final class PackageTombstone extends Row {
  String get name;

  DateTime get moderatedAt;

  /// The previous publisher id (null, if the package did not have a publisher).
  String? get publisherId;

  /// List of `User.userId` of previous uploaders.
  JsonValue get uploadersJson;

  /// List of previous versions.
  JsonValue get versionsJson;
}

extension PackageTombstoneExt on PackageTombstone {
  /// The `User.userId` list of previous uploaders.
  List<String> get uploaders => (uploadersJson.value as List).cast<String>();

  /// The list of previous versions.
  List<String> get versions => (versionsJson.value as List).cast<String>();
}

/// An authenticated request from a package administrator to delete a package
/// or a subset of its versions.
///
/// The free-text reason is sent only by email to `support@pub.dev` and is not
/// stored in this table.
@PrimaryKey(['id'])
abstract final class PackageDeletionRequest extends Row {
  /// UUIDv4 identifier, also used as the local part of the `Message-ID` header
  /// on the email sent to `support@pub.dev`.
  String get id;

  /// The package name. Intentionally not a foreign key so records survive
  /// package removal until [expiresAt].
  @Index.field()
  String get package;

  /// The `User.userId` of the package administrator who submitted the request.
  @Index.field()
  String get requestedByUserId;

  /// JSON array of canonical version strings to delete, or `null` when
  /// requesting deletion of the entire package.
  JsonValue? get versionsJson;

  /// JSON array of all visible version strings when the request was submitted.
  JsonValue get snapshotVersionsJson;

  /// One of the `PackageDeletionReasonCategory` values.
  String get reasonCategory;

  /// One of the `PackageDeletionRequestStatus` values.
  @Index.field()
  String get status;

  /// When the request was submitted (UTC).
  DateTime get createdAt;

  /// When the request was fulfilled, rejected, or withdrawn (UTC).
  DateTime? get resolvedAt;

  /// The `User.userId` (on withdrawal) or service agent ID (on fulfillment or
  /// rejection) that resolved the request.
  String? get resolvedBy;

  /// When the request expires and becomes eligible for cleanup (UTC).
  @Index.field()
  DateTime get expiresAt;
}

extension PackageDeletionRequestExt on PackageDeletionRequest {
  /// Whether this request targets the entire package rather than specific
  /// versions.
  bool get isWholePackage => versionsJson == null;

  /// The requested canonical versions, or `null` for a whole-package request.
  List<String>? get versions => versionsJson == null
      ? null
      : List<String>.unmodifiable((versionsJson!.value as List).cast<String>());

  /// The visible versions present when the request was submitted.
  List<String> get snapshotVersions => List<String>.unmodifiable(
    (snapshotVersionsJson.value as List).cast<String>(),
  );

  /// Whether this request has expired as of [timestamp].
  bool isExpiredAt(DateTime timestamp) => !expiresAt.isAfter(timestamp);
}

/// Entity representing a reserved package: the name is available only for a
/// subset of the users (`@google.com` + a list of emails).
@PrimaryKey(['name'])
abstract final class ReservedPackage extends Row {
  String get name;

  DateTime get createdAt;

  /// List of email addresses that are allowed to claim this package name,
  /// on top of the `@google.com` addresses.
  JsonValue get emailsJson;
}

extension ReservedPackageExt on ReservedPackage {
  /// The list of email addresses allowed to claim this package name.
  List<String> get emails => (emailsJson.value as List).cast<String>();
}

/// The per-package rolling download counts (`CountData`).
@PrimaryKey(['package'])
abstract final class DownloadCount extends Row {
  String get package;

  /// The timestamp when the row was last updated.
  DateTime get updatedAt;

  /// JSON-encoded `CountData` (total + major/minor/patch range counts).
  JsonValue get countDataJson;
}

extension DownloadCountExt on DownloadCount {
  /// The decoded rolling download counts.
  CountData get countData =>
      CountData.fromJson((countDataJson.value as Map).cast<String, dynamic>());
}
