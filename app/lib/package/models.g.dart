// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LatestReleases _$LatestReleasesFromJson(Map<String, dynamic> json) =>
    LatestReleases(
      stable: Release.fromJson(json['stable'] as Map<String, dynamic>),
      prerelease: json['prerelease'] == null
          ? null
          : Release.fromJson(json['prerelease'] as Map<String, dynamic>),
      preview: json['preview'] == null
          ? null
          : Release.fromJson(json['preview'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$LatestReleasesToJson(LatestReleases instance) =>
    <String, dynamic>{
      'stable': instance.stable,
      'prerelease': instance.prerelease,
      'preview': instance.preview,
    };

Release _$ReleaseFromJson(Map<String, dynamic> json) => Release(
  version: json['version'] as String,
  published: DateTime.parse(json['published'] as String),
);

Map<String, dynamic> _$ReleaseToJson(Release instance) => <String, dynamic>{
  'version': instance.version,
  'published': instance.published.toIso8601String(),
};

PublishingConfig _$PublishingConfigFromJson(Map<String, dynamic> json) =>
    PublishingConfig(
      githubConfig: json['githubConfig'] == null
          ? null
          : GitHubPublishingConfig.fromJson(
              json['githubConfig'] as Map<String, dynamic>,
            ),
      githubLock: json['githubLock'] == null
          ? null
          : GitHubPublishingLock.fromJson(
              json['githubLock'] as Map<String, dynamic>,
            ),
      gcpConfig: json['gcpConfig'] == null
          ? null
          : GcpPublishingConfig.fromJson(
              json['gcpConfig'] as Map<String, dynamic>,
            ),
      gcpLock: json['gcpLock'] == null
          ? null
          : GcpPublishingLock.fromJson(json['gcpLock'] as Map<String, dynamic>),
      manualConfig: json['manualConfig'] == null
          ? null
          : ManualPublishingConfig.fromJson(
              json['manualConfig'] as Map<String, dynamic>,
            ),
      attestationConfig: json['attestationConfig'] == null
          ? null
          : AttestationPublishingConfig.fromJson(
              json['attestationConfig'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$PublishingConfigToJson(PublishingConfig instance) =>
    <String, dynamic>{
      'githubConfig': ?instance.githubConfig?.toJson(),
      'githubLock': ?instance.githubLock?.toJson(),
      'gcpConfig': ?instance.gcpConfig?.toJson(),
      'gcpLock': ?instance.gcpLock?.toJson(),
      'manualConfig': ?instance.manualConfig?.toJson(),
      'attestationConfig': ?instance.attestationConfig?.toJson(),
    };

GitHubPublishingLock _$GitHubPublishingLockFromJson(
  Map<String, dynamic> json,
) => GitHubPublishingLock(
  repositoryOwnerId: json['repositoryOwnerId'] as String,
  repositoryId: json['repositoryId'] as String,
);

Map<String, dynamic> _$GitHubPublishingLockToJson(
  GitHubPublishingLock instance,
) => <String, dynamic>{
  'repositoryOwnerId': instance.repositoryOwnerId,
  'repositoryId': instance.repositoryId,
};

GcpPublishingLock _$GcpPublishingLockFromJson(Map<String, dynamic> json) =>
    GcpPublishingLock(oauthUserId: json['oauthUserId'] as String);

Map<String, dynamic> _$GcpPublishingLockToJson(GcpPublishingLock instance) =>
    <String, dynamic>{'oauthUserId': instance.oauthUserId};

VersionProvenance _$VersionProvenanceFromJson(Map<String, dynamic> json) =>
    VersionProvenance(
      repository: json['repository'] as String,
      repositoryId: json['repositoryId'] as String?,
      repositoryOwnerId: json['repositoryOwnerId'] as String?,
      workflowPath: json['workflowPath'] as String?,
      ref: json['ref'] as String?,
      commitSha: json['commitSha'] as String?,
      runUrl: json['runUrl'] as String?,
      signer: json['signer'] as String,
      issuer: json['issuer'] as String,
      transparencyLogIndex: (json['transparencyLogIndex'] as num?)?.toInt(),
      transparencyLogId: json['transparencyLogId'] as String?,
      transparencyLogIntegratedTime:
          json['transparencyLogIntegratedTime'] == null
          ? null
          : DateTime.parse(json['transparencyLogIntegratedTime'] as String),
    );

Map<String, dynamic> _$VersionProvenanceToJson(VersionProvenance instance) =>
    <String, dynamic>{
      'repository': instance.repository,
      'repositoryId': ?instance.repositoryId,
      'repositoryOwnerId': ?instance.repositoryOwnerId,
      'workflowPath': ?instance.workflowPath,
      'ref': ?instance.ref,
      'commitSha': ?instance.commitSha,
      'runUrl': ?instance.runUrl,
      'signer': instance.signer,
      'issuer': instance.issuer,
      'transparencyLogIndex': ?instance.transparencyLogIndex,
      'transparencyLogId': ?instance.transparencyLogId,
      'transparencyLogIntegratedTime': ?instance.transparencyLogIntegratedTime
          ?.toIso8601String(),
    };

PackageView _$PackageViewFromJson(Map<String, dynamic> json) => PackageView(
  screenshots: (json['screenshots'] as List<dynamic>?)
      ?.map((e) => ProcessedScreenshot.fromJson(e as Map<String, dynamic>))
      .toList(),
  name: json['name'] as String,
  releases: LatestReleases.fromJson(json['releases'] as Map<String, dynamic>),
  ellipsizedDescription: json['ellipsizedDescription'] as String?,
  created: DateTime.parse(json['created'] as String),
  publisherId: json['publisherId'] as String?,
  isPending: json['isPending'] as bool?,
  likes: (json['likes'] as num).toInt(),
  grantedPubPoints: (json['grantedPubPoints'] as num?)?.toInt(),
  maxPubPoints: (json['maxPubPoints'] as num?)?.toInt(),
  tags: (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList(),
  replacedBy: json['replacedBy'] as String?,
  spdxIdentifiers: (json['spdxIdentifiers'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  apiPages: (json['apiPages'] as List<dynamic>?)
      ?.map((e) => ApiPageRef.fromJson(e as Map<String, dynamic>))
      .toList(),
  topics: (json['topics'] as List<dynamic>?)?.map((e) => e as String).toList(),
);

Map<String, dynamic> _$PackageViewToJson(PackageView instance) =>
    <String, dynamic>{
      'name': instance.name,
      'releases': instance.releases,
      'ellipsizedDescription': ?instance.ellipsizedDescription,
      'created': instance.created.toIso8601String(),
      'publisherId': ?instance.publisherId,
      'isPending': instance.isPending,
      'likes': instance.likes,
      'grantedPubPoints': ?instance.grantedPubPoints,
      'maxPubPoints': ?instance.maxPubPoints,
      'tags': instance.tags,
      'replacedBy': ?instance.replacedBy,
      'spdxIdentifiers': ?instance.spdxIdentifiers,
      'apiPages': ?instance.apiPages,
      'screenshots': ?instance.screenshots,
      'topics': ?instance.topics,
    };
