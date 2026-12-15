// Copyright (c) 2025, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:typed_data';

import 'package:_pub_shared/search/tags.dart'
    show PackageTags, PackageVersionTags;
import 'package:clock/clock.dart';
import 'package:pub_dev/package/model_properties.dart' show Pubspec;
import 'package:pub_dev/package/models.dart'
    show
        LatestReleases,
        PublishingConfig,
        QualifiedVersionKey,
        robotsVisibilityMaxAge,
        robotsVisibilityMinAge;
import 'package:pub_dev/publisher/models.dart' show PublisherStatus;
import 'package:pub_dev/service/download_counts/download_counts.dart';
import 'package:pub_semver/pub_semver.dart' show Version;
import 'package:typed_sql/typed_sql.dart';

part 'schema.g.dart';
part 'schema.account.dart';
part 'schema.audit.dart';
part 'schema.consent.dart';
part 'schema.email.dart';
part 'schema.global_lock.dart';
part 'schema.moderation.dart';
part 'schema.neat_task.dart';
part 'schema.package.dart';
part 'schema.publisher.dart';
part 'schema.security_advisory.dart';
part 'schema.support.dart';
part 'schema.task.dart';

@SqlOverride.schema(naming: .snake_case)
abstract final class PrimarySchema extends Schema {
  // account tables

  Table<UserRow> get users;

  Table<UserSession> get userSessions;

  Table<PackageLike> get packageLikes;

  // audit tables

  Table<AuditLogRecordRow> get auditLogRecords;

  Table<AuditLogAssociation> get auditLogAssociations;

  // consent tables

  Table<ConsentRow> get consents;

  // email tables

  Table<OutgoingEmailRow> get outgoingEmails;

  // global lock table

  Table<GlobalLockState> get globalLockStates;

  // moderation tables

  Table<ModerationCaseRow> get moderationCases;

  Table<ModerationActionLog> get moderationActionLogs;

  // neat periodic task status table

  Table<NeatTaskStatus> get neatTaskStatuses;

  // package tables

  Table<PackageRow> get packages;

  Table<PackageUploader> get packageUploaders;

  Table<PackageVersionRow> get packageVersions;

  Table<PackageVersionAssetRow> get packageVersionAssets;

  Table<PackageTombstone> get packageTombstones;

  Table<ReservedPackage> get reservedPackages;

  Table<DownloadCount> get downloadCounts;

  // publisher tables

  Table<PublisherRow> get publishers;

  Table<PublisherMemberRow> get publisherMembers;

  // security advisory tables

  Table<SecurityAdvisoryRow> get securityAdvisories;

  Table<SecurityAdvisoryPackage> get securityAdvisoryPackages;

  // support tables

  Table<SupportRequest> get supportRequests;

  // task tables

  Table<Task> get tasks;

  Table<TaskDependency> get taskDependencies;

  Table<TaskVersion> get taskVersions;

  Table<TaskAbortedToken> get taskAbortedTokens;
}
