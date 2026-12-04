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

  /// The verified Sigstore build provenance of the version, if published with
  /// an attestation.
  JsonValue? get provenanceJson;

  /// The SLSA provenance level (e.g. 2) if this version is attested.
  int? get slsaLevel;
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

  VersionProvenance? get provenance {
    final json = provenanceJson?.value;
    if (json == null) return null;
    return VersionProvenance.fromJson((json as Map).cast<String, dynamic>());
  }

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

@visibleForTesting
PackageRow createPackageRowForTest({
  required String name,
  required DateTime createdAt,
  DateTime? updatedAt,
  DateTime? lastVersionPublishedAt,
  required String latestVersion,
  DateTime? latestPublishedAt,
  String? latestPrereleaseVersion,
  DateTime? latestPrereleasePublishedAt,
  String? latestPreviewVersion,
  DateTime? latestPreviewPublishedAt,
  String? publisherId,
  int versionsCount = 1,
  int likesCount = 0,
  bool isDiscontinued = false,
  String? replacedBy,
  bool isUnlisted = false,
  bool isModerated = false,
  DateTime? moderatedAt,
  bool isAdminDeleted = false,
  DateTime? adminDeletedAt,
  List<String> assignedTags = const [],
  List<String> deletedVersions = const [],
  PublishingConfig? publishingConfig,
  DateTime? latestAdvisoryAt,
}) => _$PackageRow._(
  name,
  createdAt,
  updatedAt ?? createdAt,
  lastVersionPublishedAt ?? createdAt,
  latestVersion,
  latestPublishedAt ?? createdAt,
  latestPrereleaseVersion,
  latestPrereleasePublishedAt,
  latestPreviewVersion,
  latestPreviewPublishedAt,
  publisherId,
  versionsCount,
  likesCount,
  isDiscontinued,
  replacedBy,
  isUnlisted,
  isModerated,
  moderatedAt,
  isAdminDeleted,
  adminDeletedAt,
  JsonValue(assignedTags),
  JsonValue(deletedVersions),
  publishingConfig == null ? null : JsonValue(publishingConfig.toJson()),
  latestAdvisoryAt,
);

@visibleForTesting
PackageVersionRow createPackageVersionRowForTest({
  required String package,
  required String version,
  required DateTime createdAt,
  Uint8List? sha256,
  required Map<String, dynamic> pubspecJson,
  List<String> libraries = const [],
  String uploader = 'test@example.com',
  String? publisherId,
  bool isRetracted = false,
  DateTime? retractedAt,
  bool isModerated = false,
  DateTime? moderatedAt,
  bool isAdminDeleted = false,
  DateTime? adminDeletedAt,
  VersionProvenance? provenance,
  int? slsaLevel,
}) => _$PackageVersionRow._(
  package,
  version,
  createdAt,
  sha256,
  JsonValue(pubspecJson),
  JsonValue(libraries),
  uploader,
  publisherId,
  isRetracted,
  retractedAt,
  isModerated,
  moderatedAt,
  isAdminDeleted,
  adminDeletedAt,
  provenance == null ? null : JsonValue(provenance.toJson()),
  slsaLevel,
);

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
