// Copyright (c) 2014, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:_pub_shared/data/package_api.dart';
import 'package:_pub_shared/search/tags.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:pana/models.dart';
import 'package:pub_dev/service/download_counts/download_counts.dart';
import 'package:pub_semver/pub_semver.dart';

import '../database/schema.dart'
    show
        PackageRow,
        PackageRowExt,
        PackageVersionAssetRow,
        PackageVersionRow,
        PackageVersionRowExt;
import '../package/model_properties.dart';
import '../scorecard/models.dart';
import '../search/search_service.dart' show ApiPageRef;
import '../shared/datastore.dart' as db;
import '../shared/exceptions.dart';
import '../shared/urls.dart' as urls;
import '../shared/utils.dart';

part 'models.g.dart';

/// The age of package (the last version published) after it is hidden in
/// `robots.txt`.
const robotsVisibilityMaxAge = Duration(days: 365 * 2);

/// The age of package (the first version published) after it is shown in
/// `sitemap.txt`. During this time, the package is marked as `noindex`.
///
/// This gives administrators time to detect and remove spam packages, reducing
/// their attractiveness to spammers.
const robotsVisibilityMinAge = Duration(days: 3);

/// Legacy Datastore entity, no longer written or read.
///
/// The source of truth is the SQL `packages` table.
///
/// TODO: remove after the Datastore entities have been deleted by
/// `backfill_new_fields`.
@db.Kind(name: 'Package', idType: db.IdType.String)
class Package extends db.ExpandoModel<String> {}

/// Whether the prerelease version is newer than both the stable and the
/// preview versions.
bool shouldShowPrereleaseVersion({
  required String stable,
  required String? prerelease,
  required String? preview,
}) {
  if (prerelease == null) return false;
  final prereleaseVersion = Version.parse(prerelease);
  return Version.parse(stable) < prereleaseVersion &&
      (preview == null || Version.parse(preview) < prereleaseVersion);
}

/// The input of [computeLatestVersions].
class VersionCandidate {
  final String version;
  final DateTime created;
  final bool isRetracted;
  final bool isVisible;
  final Pubspec pubspec;

  VersionCandidate({
    required this.version,
    required this.created,
    required this.isRetracted,
    required this.isVisible,
    required this.pubspec,
  });
}

/// The package fields that are derived from the set of versions.
class LatestVersions {
  final String stable;
  final DateTime stablePublished;
  final String? prerelease;
  final DateTime? prereleasePublished;
  final String? preview;
  final DateTime? previewPublished;
  final DateTime lastVersionPublished;
  final int versionCount;

  LatestVersions({
    required this.stable,
    required this.stablePublished,
    required this.prerelease,
    required this.prereleasePublished,
    required this.preview,
    required this.previewPublished,
    required this.lastVersionPublished,
    required this.versionCount,
  });
}

/// Selects the stable, prerelease and preview versions of a package from all
/// of its [versions], using the current Dart and Flutter SDK versions.
///
/// Throws [NotAcceptableException] if there are no visible versions.
LatestVersions computeLatestVersions(
  Iterable<VersionCandidate> versions, {
  required Version dartSdkVersion,
  required Version flutterSdkVersion,
}) {
  final all = versions.toList();
  final isAllRetracted = all.every((v) => v.isRetracted);
  if (all.every((v) => !v.isVisible)) {
    throw NotAcceptableException('No visible versions left.');
  }

  VersionCandidate? stable;
  VersionCandidate? preview;
  VersionCandidate? prerelease;
  DateTime? lastVersionPublished;
  var versionCount = 0;

  for (final pv in all) {
    if (!pv.isVisible) {
      continue;
    }

    versionCount++;

    // `lastVersionPublished` is updated regardless of its retracted status.
    if (lastVersionPublished == null ||
        lastVersionPublished.isBefore(pv.created)) {
      lastVersionPublished = pv.created;
    }

    // Skip retracted versions if there is a non-retracted version,
    // otherwise process all of the retracted ones.
    if (pv.isRetracted && !isAllRetracted) {
      continue;
    }

    final newVersion = Version.parse(pv.version);
    final isOnPreviewSdk = pv.pubspec.isPreviewForCurrentSdk(
      dartSdkVersion: dartSdkVersion,
      flutterSdkVersion: flutterSdkVersion,
    );
    final isOnStableSdk = !isOnPreviewSdk;

    if (stable == null) {
      stable = pv;
    } else {
      final current = Version.parse(stable.version);
      if (isNewer(current, newVersion, pubSorted: true) &&
          (current.isPreRelease || isOnStableSdk)) {
        stable = pv;
      }
    }

    if (preview == null ||
        isNewer(Version.parse(preview.version), newVersion, pubSorted: true)) {
      preview = pv;
    }

    if (prerelease == null ||
        isNewer(
          Version.parse(prerelease.version),
          newVersion,
          pubSorted: false,
        )) {
      prerelease = pv;
    }
  }

  return LatestVersions(
    stable: stable!.version,
    stablePublished: stable.created,
    prerelease: prerelease?.version,
    prereleasePublished: prerelease?.created,
    preview: preview?.version,
    previewPublished: preview?.created,
    lastVersionPublished: lastVersionPublished!,
    versionCount: versionCount,
  );
}

/// Whether the preview version is newer than the stable version.
bool shouldShowPreviewVersion({
  required String stable,
  required String? preview,
}) {
  if (preview == null) return false;
  return Version.parse(stable) < Version.parse(preview);
}

/// Describes the various categories of latest releases.
@JsonSerializable()
class LatestReleases {
  final Release stable;
  final Release? prerelease;
  final Release? preview;

  LatestReleases({required this.stable, this.prerelease, this.preview});

  factory LatestReleases.fromJson(Map<String, dynamic> json) =>
      _$LatestReleasesFromJson(json);

  /// Selects the releases to display, based on the version ordering rules:
  /// the prerelease and preview are only included if they are newer than
  /// the stable version (and the prerelease is newer than the preview).
  factory LatestReleases.select({
    required String stable,
    required DateTime stablePublished,
    String? prerelease,
    DateTime? prereleasePublished,
    String? preview,
    DateTime? previewPublished,
  }) {
    return LatestReleases(
      stable: Release(version: stable, published: stablePublished),
      prerelease:
          shouldShowPrereleaseVersion(
            stable: stable,
            prerelease: prerelease,
            preview: preview,
          )
          ? Release(version: prerelease!, published: prereleasePublished!)
          : null,
      preview: shouldShowPreviewVersion(stable: stable, preview: preview)
          ? Release(version: preview!, published: previewPublished!)
          : null,
    );
  }

  Map<String, dynamic> toJson() => _$LatestReleasesToJson(this);

  bool get showPrerelease =>
      prerelease != null && stable.version != prerelease!.version;
  bool get showPreview => preview != null && stable.version != preview!.version;
}

@JsonSerializable()
class Release {
  final String version;
  final DateTime published;

  Release({required this.version, required this.published});

  factory Release.fromJson(Map<String, dynamic> json) =>
      _$ReleaseFromJson(json);

  Map<String, dynamic> toJson() => _$ReleaseToJson(this);
}

@JsonSerializable(explicitToJson: true, includeIfNull: false)
class PublishingConfig {
  GitHubPublishingConfig? githubConfig;
  GitHubPublishingLock? githubLock;

  /// Set when publishing from GitHub Actions was disabled automatically,
  /// cleared together with [githubLock] when a package admin changes the
  /// enabled state or the repository of the GitHub configuration.
  AutomatedPublishingDisabledInfo? githubDisabledInfo;
  GcpPublishingConfig? gcpConfig;
  GcpPublishingLock? gcpLock;

  /// Set when publishing with a Google Cloud service account was disabled
  /// automatically, cleared together with [gcpLock] when a package admin
  /// changes the enabled state or the service account email of the Google
  /// Cloud configuration.
  AutomatedPublishingDisabledInfo? gcpDisabledInfo;
  ManualPublishingConfig? manualConfig;

  PublishingConfig({
    this.githubConfig,
    this.githubLock,
    this.githubDisabledInfo,
    this.gcpConfig,
    this.gcpLock,
    this.gcpDisabledInfo,
    this.manualConfig,
  });

  factory PublishingConfig.fromJson(Map<String, dynamic> json) =>
      _$PublishingConfigFromJson(json);

  Map<String, dynamic> toJson() => _$PublishingConfigToJson(this);
}

/// Describes why and when an automated publishing method was disabled by
/// the system (not by a package admin).
@JsonSerializable(explicitToJson: true, includeIfNull: false)
class AutomatedPublishingDisabledInfo {
  /// The [reason] code used when the identifiers of the publishing agent did
  /// not match the ones stored at the first successful publishing.
  static const identifiersChanged = 'identifiers-changed';

  final DateTime disabled;

  /// A stable code describing the reason, see [identifiersChanged].
  final String reason;

  AutomatedPublishingDisabledInfo({
    required this.disabled,
    required this.reason,
  });

  factory AutomatedPublishingDisabledInfo.fromJson(Map<String, dynamic> json) =>
      _$AutomatedPublishingDisabledInfoFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AutomatedPublishingDisabledInfoToJson(this);
}

@JsonSerializable(explicitToJson: true, includeIfNull: false)
class GitHubPublishingLock {
  final String repositoryOwnerId;
  final String repositoryId;

  GitHubPublishingLock({
    required this.repositoryOwnerId,
    required this.repositoryId,
  });

  factory GitHubPublishingLock.fromJson(Map<String, dynamic> json) =>
      _$GitHubPublishingLockFromJson(json);

  Map<String, dynamic> toJson() => _$GitHubPublishingLockToJson(this);
}

@JsonSerializable(explicitToJson: true, includeIfNull: false)
class GcpPublishingLock {
  final String oauthUserId;

  GcpPublishingLock({required this.oauthUserId});

  factory GcpPublishingLock.fromJson(Map<String, dynamic> json) =>
      _$GcpPublishingLockFromJson(json);

  Map<String, dynamic> toJson() => _$GcpPublishingLockToJson(this);
}

/// Legacy Datastore entity, no longer written or read.
///
/// The source of truth is the SQL `package_versions` table.
///
/// TODO: remove after the Datastore entities have been deleted by
/// `backfill_new_fields`.
@db.Kind(name: 'PackageVersion', idType: db.IdType.String)
class PackageVersion extends db.ExpandoModel<String> {}

/// Legacy Datastore entity, no longer written or read.
///
/// TODO: remove after the Datastore entities have been deleted by
/// `backfill_new_fields`.
@db.Kind(name: 'PackageVersionInfo', idType: db.IdType.String)
class PackageVersionInfo extends db.ExpandoModel<String> {}

/// The kind classifier of the extracted [PackageVersionAsset].
abstract class AssetKind {
  static const pubspec = 'pubspec';
  static const readme = 'readme';
  static const changelog = 'changelog';
  static const example = 'example';
  static const license = 'license';
}

/// Legacy Datastore entity, no longer written or read.
///
/// The source of truth is the SQL `package_version_assets` table.
///
/// TODO: remove after the Datastore entities have been deleted by
/// `backfill_new_fields`.
@db.Kind(name: 'PackageVersionAsset', idType: db.IdType.String)
class PackageVersionAsset extends db.ExpandoModel {}

/// Legacy Datastore entity, no longer written or read.
///
/// The source of truth is the SQL `PackageTombstone`.
///
/// TODO: remove after the Datastore entities have been deleted by
/// `backfill_new_fields`.
@db.Kind(name: 'ModeratedPackage', idType: db.IdType.String)
@Deprecated('No longer in use.')
class ModeratedPackage extends db.ExpandoModel<String> {}

/// An identifier to point to a specific [package] and [version].
class QualifiedVersionKey {
  final String? package;
  final String? version;

  QualifiedVersionKey({required this.package, required this.version});

  /// The qualified key in `<package>/<version>` format.
  String get qualifiedVersion => Uri(pathSegments: [package!, version!]).path;

  String assetId(String kind) =>
      Uri(pathSegments: [package!, version!, kind]).path;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QualifiedVersionKey &&
          runtimeType == other.runtimeType &&
          package == other.package &&
          version == other.version;

  @override
  int get hashCode => package.hashCode ^ version.hashCode;

  @override
  String toString() => qualifiedVersion;
}

/// An extract of [Package] and [PackageVersion], for
/// display-only uses.
@JsonSerializable(includeIfNull: false)
class PackageView {
  final String name;
  final LatestReleases releases;
  final String? ellipsizedDescription;

  /// The date when the package was first published.
  final DateTime created;
  final String? publisherId;
  final bool isPending;

  final int likes;

  /// The package's granted points from pana and dartdoc analysis.
  /// May be `null` if the analysis is not available yet.
  final int? grantedPubPoints;

  /// The package's max points from pana and dartdoc analysis.
  /// May be `null` if the analysis is not available yet.
  final int? maxPubPoints;

  final List<String> tags;

  /// The package that should be used instead of the current package.
  /// May have a value only if the package is discontinued.
  final String? replacedBy;

  /// The recognized SPDX identifiers of the licenses for the package.
  final List<String>? spdxIdentifiers;
  final List<ApiPageRef>? apiPages;
  final List<ProcessedScreenshot>? screenshots;

  final List<String>? topics;

  PackageView({
    this.screenshots,
    required this.name,
    required this.releases,
    this.ellipsizedDescription,
    required this.created,
    this.publisherId,
    bool? isPending,
    required this.likes,
    this.grantedPubPoints,
    this.maxPubPoints,
    List<String>? tags,
    this.replacedBy,
    this.spdxIdentifiers,
    this.apiPages,
    this.topics,
  }) : isPending = isPending ?? false,
       tags = tags ?? <String>[];

  factory PackageView.fromJson(Map<String, dynamic> json) =>
      _$PackageViewFromJson(json);

  factory PackageView.fromModel({
    required PackageRow package,
    required LatestReleases releases,
    PackageVersionRow? version,
    required ScoreCardData scoreCard,
    required int likes,
    List<ApiPageRef>? apiPages,
  }) {
    final tags = <String>{
      ...package.getTags(),
      ...?version?.getTags(),
      ...?scoreCard.derivedTags,
    };
    return PackageView(
      name: package.name,
      releases: releases,
      ellipsizedDescription: version?.ellipsizedDescription,
      created: package.createdAt,
      publisherId: package.publisherId,
      isPending: scoreCard.isPending,
      likes: likes,
      grantedPubPoints: scoreCard.grantedPubPoints,
      maxPubPoints: scoreCard.maxPubPoints,
      tags: tags.toList(),
      replacedBy: package.replacedBy,
      spdxIdentifiers: scoreCard.panaReport?.licenses
          ?.map((e) => e.spdxIdentifier)
          .toList(),
      apiPages: apiPages,
      screenshots: scoreCard.panaReport?.screenshots,
      topics: version?.pubspec.canonicalizedTopics,
    );
  }

  PackageView change({List<ApiPageRef>? apiPages}) {
    return PackageView(
      name: name,
      releases: releases,
      ellipsizedDescription: ellipsizedDescription,
      created: created,
      publisherId: publisherId,
      isPending: isPending,
      likes: likes,
      grantedPubPoints: grantedPubPoints,
      maxPubPoints: maxPubPoints,
      tags: tags,
      replacedBy: replacedBy,
      spdxIdentifiers: spdxIdentifiers,
      apiPages: apiPages ?? this.apiPages,
      screenshots: screenshots,
      topics: topics,
    );
  }

  Map<String, dynamic> toJson() => _$PackageViewToJson(this);

  bool get isDiscontinued => tags.contains(PackageTags.isDiscontinued);
  bool get isLegacy => tags.contains(PackageVersionTags.isLegacy);
  bool get isObsolete => tags.contains(PackageVersionTags.isObsolete);
}

/// The URLs provided by the package's pubspec or inferred from the homepage.
class PackageLinks {
  /// `homepage` property in `pubspec.yaml`
  final String? homepageUrl;

  /// `documentation` property in `pubspec.yaml`
  final String? documentationUrl;

  /// `repository` property in `pubspec.yaml`, or if not specified, an inferred
  /// URL from [homepageUrl].
  final String? repositoryUrl;

  /// `issue_tracker` property in `pubspec.yaml`, or if not specified, an
  /// inferred URL from [repositoryUrl].
  final String? issueTrackerUrl;

  /// The link to `CONTRIBUTING.md` in the git repository (when the repository is verified).
  final String? contributingUrl;

  /// The `funding` URLs from `pubspec.yaml`.
  final List<Uri> fundingUris;

  PackageLinks._({
    this.homepageUrl,
    String? documentationUrl,
    this.repositoryUrl,
    this.issueTrackerUrl,
    this.contributingUrl,
    List<Uri>? fundingUris,
  }) : documentationUrl = urls.hideUserProvidedDocUrl(documentationUrl)
           ? null
           : documentationUrl,
       fundingUris = fundingUris ?? <Uri>[];

  factory PackageLinks.infer({
    String? homepageUrl,
    String? documentationUrl,
    String? repositoryUrl,
    String? issueTrackerUrl,
    List<Uri>? fundingUris,
  }) {
    repositoryUrl ??= urls.inferRepositoryUrl(homepageUrl);
    issueTrackerUrl ??= urls.inferIssueTrackerUrl(repositoryUrl);
    return PackageLinks._(
      homepageUrl: homepageUrl,
      documentationUrl: documentationUrl,
      repositoryUrl: repositoryUrl,
      issueTrackerUrl: issueTrackerUrl,
      fundingUris: fundingUris,
    );
  }
}

/// Common data structure shared between package pages.
class PackagePageData {
  final PackageRow package;
  final LatestReleases latestReleases;
  final PackageVersionRow version;
  final List<String> assets;
  final PackageVersionAssetRow? asset;
  final ScoreCardData scoreCard;
  final bool isAdmin;
  final bool isLiked;
  final int likesCount;
  final WeeklyDownloadCounts? weeklyDownloadCounts;
  PackageView? _view;

  PackagePageData({
    required this.package,
    required this.version,
    required this.assets,
    required this.asset,
    required this.scoreCard,
    required this.isAdmin,
    required this.isLiked,
    required this.likesCount,
    required this.weeklyDownloadCounts,
  }) : latestReleases = package.latestReleases;

  bool get hasReadme => assets.contains(AssetKind.readme);
  bool get hasChangelog => assets.contains(AssetKind.changelog);
  bool get hasExample => assets.contains(AssetKind.example);
  bool get hasLicense => assets.contains(AssetKind.license);
  bool get hasPubspec => assets.contains(AssetKind.pubspec);

  bool get isLatestStable => version.version == package.latestVersion;

  late final packageLinks = () {
    // If the repository failed the verification tests, we are not displaying
    // any links.
    final result = scoreCard.panaReport?.result;
    final repositoryStatus = result?.repositoryStatus;
    if (repositoryStatus == RepositoryStatus.failed) {
      return PackageLinks._();
    }

    // If the analysis completed, return the URLs from it.
    if (result != null) {
      return PackageLinks._(
        homepageUrl: result.homepageUrl,
        repositoryUrl: result.repositoryUrl,
        issueTrackerUrl: result.issueTrackerUrl,
        documentationUrl: result.documentationUrl,
        contributingUrl: result.contributingUrl,
        fundingUris: result.fundingUrls?.map(Uri.parse).toList(),
      );
    }

    // Fallback: if the analysis did not complete yet, display inferred URLs from pubspec.yaml
    final pubspec = version.pubspec;
    return PackageLinks.infer(
      homepageUrl: pubspec.homepage,
      documentationUrl: pubspec.documentation,
      repositoryUrl: pubspec.repository,
      issueTrackerUrl: pubspec.issueTracker,
      fundingUris: pubspec.funding,
    );
  }();

  /// The URL resolver using a verified repository
  /// (unless the verification explicitly failed).
  late final urlResolverFn = () {
    final result = scoreCard.panaReport?.result;
    final status = result?.repositoryStatus;
    if (status == RepositoryStatus.failed) {
      return null;
    }
    return result?.repository?.resolveUrl;
  }();

  PackageView toPackageView() {
    return _view ??= PackageView.fromModel(
      package: package,
      releases: latestReleases,
      version: version,
      scoreCard: scoreCard,
      likes: likesCount,
    );
  }
}

/// Describes the list of packages names and the continuation token for the next page.
class PackageListPage {
  final List<String> packages;
  final String? nextPackage;

  PackageListPage({required this.packages, this.nextPackage});
}
