// Copyright (c) 2020, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:meta/meta.dart';
import 'package:pub_dev/account/agent.dart';
import 'package:pub_dev/admin/actions/actions.dart';
import 'package:pub_dev/service/rate_limit/rate_limit.dart';

import '../shared/datastore.dart' as db;
import '../shared/urls.dart';
import '../shared/utils.dart' show createUuid;

@visibleForTesting
final auditLogRecordExpiresInFarFuture = DateTime.utc(9999, 12, 31, 23, 59, 59);
final _shortTermExpireThreshold = auditLogRecordExpiresInFarFuture.subtract(
  Duration(days: 1),
);
final _defaultExpires = Duration(days: 61);

/// A single audit-log record reduced to the fields needed to render it in an
/// activity-log table.
class AuditLogRecordView {
  final String recordId;
  final DateTime createdAt;
  final DateTime expiresAt;
  final String summary;

  AuditLogRecordView({
    required this.recordId,
    required this.createdAt,
    required this.expiresAt,
    required this.summary,
  });

  /// Whether this record expires in the near future, as opposed to package
  /// publication events that are kept (practically) indefinitely.
  bool get isKeptShortTerm => expiresAt.isBefore(_shortTermExpireThreshold);
}

/// A single page of log records.
class AuditLogRecordPage {
  final List<AuditLogRecordView> records;
  final String? nextTimestamp;

  AuditLogRecordPage(this.records, this.nextTimestamp);

  bool get hasNextPage => nextTimestamp != null;
}

/// A cached, denormalized view of an [AuditLogEntry], carrying only the
/// fields consumed by rate limiting checks.
class AuditLogRecordCacheEntry {
  final String id;
  final DateTime created;
  final String kind;
  final String agent;
  final List<String> users;
  final List<String> packages;

  AuditLogRecordCacheEntry({
    required this.id,
    required this.created,
    required this.kind,
    required this.agent,
    required this.users,
    required this.packages,
  });
}

/// Legacy Datastore entity, no longer written or read.
///
/// TODO: remove after the Datastore entities have been deleted by
/// `backfill_new_fields`.
@db.Kind(name: 'AuditLogRecord', idType: db.IdType.String)
class AuditLogRecord extends db.ExpandoModel<String> {}

/// An audit log record that is persisted in SQL.
class AuditLogEntry {
  String? id;

  DateTime? created;

  /// [DateTime] after which a background tasks should delete this entity.
  ///
  /// Set this to the far future ([auditLogRecordExpiresInFarFuture]) for records that
  /// shouldn't expire anytime soon.
  /// NOTE(year 9998): Migrate expiry date even further in the future.
  DateTime? expires;

  /// String identifying the kind of event recorded.
  ///
  /// Allowed values are documented in [AuditLogRecordKind].
  String? kind;

  /// user id of the user or a known service agent who initiated / authorized the recorded action.
  ///
  /// - For user accounts, this is a UUIDv4. If the user has been deleted,
  ///   it is possible that this property may not match any user.
  /// - For known service accounts this value starts with `service:` prefix.
  String? agent;

  /// Textual summary of the action that was performed in **markdown**.
  ///
  /// This summary should contain a full explanation of the action that was taken,
  /// including who authorized it, which user or resource was subject of the action.
  /// Users are identified by the email associated with their account at the point-in-time
  /// when the action was taken.
  ///
  /// The following properties are intended for presentation in a table when rendering an audit-log:
  ///  * [created]
  ///  * [kind]
  ///  * [agent] (left as `<deleted-user>` if user no longer exists)
  ///  * [summary]
  ///
  /// This can only use simple markdown formatting no block structures.
  String? summary;

  /// A free-form Map of data about the event's details.
  String? dataJson;

  /// List of user id for the users involved in this record.
  ///
  /// This is the list of users who should have this record show up in their personal audit-log.
  /// This should include [agent], as well as any users who is subject of this action, that's
  /// it should include the user who did this action, and the user who is invited/removed.
  ///
  /// This property **MUST** only be used for querying. The contents of this property is
  /// **NOT** intended for consumption or presentation by other means. It's only here
  /// to make it easy to find [AuditLogEntry]s relevant for a specific user.
  List<String>? users;

  /// List of packages involved in this record.
  ///
  /// This is the list of packages who should have this record show up in their
  /// audit-log.
  ///
  /// This property **MUST** only be used for querying. The contents of this property is
  /// **NOT** intended for consumption or presentation by other means. It's only here
  /// to make it easy to find [AuditLogEntry]s relevant for a specific package.
  List<String>? packages;

  /// List of package versions involved in this record.
  ///
  /// This is the list of package version who should have this record show up in
  /// their audit-log.
  ///
  /// The format of the list entries is `<package>/<version>`.
  ///
  /// This property **MUST** only be used for querying. The contents of this property is
  /// **NOT** intended for consumption or presentation by other means. It's only here
  /// to make it easy to find [AuditLogEntry]s relevant for a specific package version.
  List<String>? packageVersions;

  /// List of publishers involved in this record.
  ///
  /// This is the list of publishers who should have this record show up in their
  /// audit-log.
  ///
  /// This property **MUST** only be used for querying. The contents of this property is
  /// **NOT** intended for consumption or presentation by other means. It's only here
  /// to make it easy to find [AuditLogEntry]s relevant for a specific publisher.
  List<String>? publishers;

  AuditLogEntry();

  /// Init log record with default id and timestamps
  AuditLogEntry._init() {
    final now = clock.now().toUtc();
    id = createUuid();
    created = now;
    expires = now.add(_defaultExpires);
  }

  Map<String, dynamic>? get data =>
      dataJson == null ? null : json.decode(dataJson!) as Map<String, dynamic>;
  set data(Map<String, dynamic>? value) {
    dataJson = value == null ? null : json.encode(value);
  }

  /// Returns [AuditLogEntry] for the package options updated operation.
  ///
  /// Throws [RateLimitException] when the configured rate limit is reached.
  static Future<AuditLogEntry> packageOptionsUpdated({
    required AuthenticatedAgent agent,
    required String package,
    required String? publisherId,
    required List<String> options,
  }) {
    final optionsStr = options.map((o) => '`$o`').join(', ');
    return _checkRateLimit(
      AuditLogEntry._init()
        ..kind = AuditLogRecordKind.packageOptionsUpdated
        ..agent = agent.agentId
        ..summary =
            '`${agent.displayId}` updated $optionsStr of package `$package`.'
        ..data = {
          'package': package,
          if (agent.email != null) 'email': agent.email,
          if (publisherId != null) 'publisherId': publisherId,
          'options': options,
        }
        ..users = [if (agent is AuthenticatedUser) agent.userId]
        ..packages = [package]
        ..packageVersions = []
        ..publishers = [if (publisherId != null) publisherId],
    );
  }

  /// Returns [AuditLogEntry] for the package automatic publishing settings updated operation.
  ///
  /// Throws [RateLimitException] when the configured rate limit is reached.
  static Future<AuditLogEntry> packagePublicationAutomationUpdated({
    required String package,
    required String? publisherId,
    required String userId,
    required String? userEmail,
  }) {
    return _checkRateLimit(
      AuditLogEntry._init()
        ..kind = AuditLogRecordKind.packagePublicationAutomationUpdated
        ..agent = userId
        ..summary =
            '`$userEmail` updated the publication automation config of package `$package`.'
        ..data = {
          'package': package,
          'user': userEmail,
          if (publisherId != null) 'publisherId': publisherId,
        }
        ..users = [userId]
        ..packages = [package]
        ..packageVersions = []
        ..publishers = [if (publisherId != null) publisherId],
    );
  }

  /// Returns [AuditLogEntry] for the package version options updated operation.
  ///
  /// Throws [RateLimitException] when the configured rate limit is reached.
  static Future<AuditLogEntry> packageVersionOptionsUpdated({
    required AuthenticatedAgent agent,
    required String package,
    required String version,
    required String? publisherId,
    required List<String> options,
  }) {
    final optionsStr = options.map((o) => '`$o`').join(', ');
    return _checkRateLimit(
      AuditLogEntry._init()
        ..kind = AuditLogRecordKind.packageVersionOptionsUpdated
        ..agent = agent.agentId
        ..summary =
            '`${agent.displayId}` updated $optionsStr of '
            'package `$package` version `$version`.'
        ..data = {
          'package': package,
          'version': version,
          if (agent.email != null) 'email': agent.email,
          if (publisherId != null) 'publisherId': publisherId,
          'options': options,
        }
        ..users = [if (agent is AuthenticatedUser) agent.userId]
        ..packages = [package]
        ..packageVersions = ['$package/$version']
        ..publishers = [if (publisherId != null) publisherId],
    );
  }

  /// Returns [AuditLogEntry] for a package deletion request being submitted.
  ///
  /// Throws [RateLimitException] when the configured rate limit is reached.
  static Future<AuditLogEntry> packageDeletionRequested({
    required String userId,
    required String? userEmail,
    required String package,
    required String? publisherId,
    required String requestId,
    required List<String>? versions,
    required String reasonCategory,
  }) {
    final target = _formatDeletionTarget(package, versions);
    return _checkRateLimit(
      AuditLogEntry._init()
        ..kind = AuditLogRecordKind.packageDeletionRequested
        ..agent = userId
        ..summary =
            '`$userEmail` requested deletion of $target (request `$requestId`).'
        ..data = {
          'package': package,
          'requestId': requestId,
          'scope': versions == null ? 'package' : 'versions',
          if (versions != null) 'versions': List<String>.of(versions),
          'reasonCategory': reasonCategory,
          if (userEmail != null) 'email': userEmail,
          if (publisherId != null) 'publisherId': publisherId,
        }
        ..users = [userId]
        ..packages = [package]
        ..packageVersions = [
          for (final v in versions ?? const <String>[]) '$package/$v',
        ]
        ..publishers = [if (publisherId != null) publisherId],
    );
  }

  /// Returns [AuditLogEntry] for a package deletion request being withdrawn.
  ///
  /// Throws [RateLimitException] when the configured rate limit is reached.
  static Future<AuditLogEntry> packageDeletionRequestWithdrawn({
    required String userId,
    required String? userEmail,
    required String requestedByUserId,
    required String package,
    required String? publisherId,
    required String requestId,
    required List<String>? versions,
  }) {
    final target = _formatDeletionTarget(package, versions);
    return _checkRateLimit(
      AuditLogEntry._init()
        ..kind = AuditLogRecordKind.packageDeletionRequestWithdrawn
        ..agent = userId
        ..summary =
            '`$userEmail` withdrew deletion request `$requestId` for $target.'
        ..data = {
          'package': package,
          'requestId': requestId,
          'scope': versions == null ? 'package' : 'versions',
          if (versions != null) 'versions': List<String>.of(versions),
          if (userEmail != null) 'email': userEmail,
          if (publisherId != null) 'publisherId': publisherId,
        }
        ..users = {userId, requestedByUserId}.toList()
        ..packages = [package]
        ..packageVersions = [
          for (final v in versions ?? const <String>[]) '$package/$v',
        ]
        ..publishers = [if (publisherId != null) publisherId],
    );
  }

  /// Returns [AuditLogEntry] for a package deletion request being fulfilled.
  ///
  /// Throws [RateLimitException] when the configured rate limit is reached.
  static Future<AuditLogEntry> packageDeletionRequestFulfilled({
    required AuthenticatedAgent agent,
    required String requestedByUserId,
    required String package,
    required String? publisherId,
    required String requestId,
    required List<String>? versions,
  }) {
    final target = _formatDeletionTarget(package, versions);
    return _checkRateLimit(
      AuditLogEntry._init()
        ..kind = AuditLogRecordKind.packageDeletionRequestFulfilled
        ..agent = agent.agentId
        ..summary =
            '`${agent.displayId}` fulfilled deletion request `$requestId` for $target.'
        ..data = {
          'package': package,
          'requestId': requestId,
          'scope': versions == null ? 'package' : 'versions',
          if (versions != null) 'versions': List<String>.of(versions),
          if (publisherId != null) 'publisherId': publisherId,
        }
        ..users = [requestedByUserId]
        ..packages = [package]
        ..packageVersions = [
          for (final v in versions ?? const <String>[]) '$package/$v',
        ]
        ..publishers = [if (publisherId != null) publisherId],
    );
  }

  /// Returns [AuditLogEntry] for a package deletion request being rejected.
  ///
  /// Throws [RateLimitException] when the configured rate limit is reached.
  static Future<AuditLogEntry> packageDeletionRequestRejected({
    required AuthenticatedAgent agent,
    required String requestedByUserId,
    required String package,
    required String? publisherId,
    required String requestId,
    required List<String>? versions,
  }) {
    final target = _formatDeletionTarget(package, versions);
    return _checkRateLimit(
      AuditLogEntry._init()
        ..kind = AuditLogRecordKind.packageDeletionRequestRejected
        ..agent = agent.agentId
        ..summary =
            '`${agent.displayId}` rejected deletion request `$requestId` for $target.'
        ..data = {
          'package': package,
          'requestId': requestId,
          'scope': versions == null ? 'package' : 'versions',
          if (versions != null) 'versions': List<String>.of(versions),
          if (publisherId != null) 'publisherId': publisherId,
        }
        ..users = [requestedByUserId]
        ..packages = [package]
        ..packageVersions = [
          for (final v in versions ?? const <String>[]) '$package/$v',
        ]
        ..publishers = [if (publisherId != null) publisherId],
    );
  }

  static String _formatDeletionTarget(String package, List<String>? versions) {
    if (versions == null) {
      return 'package `$package`';
    }
    final label = versions.length == 1 ? 'version' : 'versions';
    final list = versions.map((v) => '`$v`').join(', ');
    return 'package `$package` $label $list';
  }

  static Map<String, dynamic> _dataForPublishing({
    required AuthenticatedAgent uploader,
  }) {
    if (uploader is AuthenticatedGitHubAction) {
      final runId = uploader.payload.runId;
      final sha = uploader.payload.sha;
      return <String, dynamic>{
        'repository': uploader.payload.repository,
        if (runId != null) 'run_id': runId,
        if (sha != null) 'sha': sha,
      };
    } else {
      return const {};
    }
  }

  static String _summaryForPublishing({
    required AuthenticatedAgent uploader,
    required String package,
    String? version,
    String? publisherId,
  }) {
    final prefix = <String>[
      'Package `$package`',
      if (version != null) ' version `$version`',
      if (publisherId != null) ' owned by publisher `$publisherId`',
    ];
    if (uploader is AuthenticatedGitHubAction) {
      final repository = uploader.payload.repository;
      final runId = uploader.payload.runId;
      final sha = uploader.payload.sha;
      final runUri = runId != null
          ? githubWorkflowRunUrl(repository: repository, runId: runId)
          : null;
      final commitUri = sha != null
          ? githubCommitUrl(repository: repository, commit: sha)
          : null;
      return [
        ...prefix,
        ' was published from GitHub Actions',
        if (runId != null) ' (`run_id`: [`$runId`]($runUri))',
        ' triggered by pushing',
        if (sha != null) ' revision [`$sha`]($commitUri)',
        ' to the `$repository` repository.',
      ].join();
    } else if (uploader is AuthenticatedGcpServiceAccount) {
      return [
        ...prefix,
        ' was published by Google Cloud service account: `${uploader.payload.email}`.',
      ].join();
    } else {
      return [...prefix, ' was published by `${uploader.displayId}`.'].join();
    }
  }

  /// Returns [AuditLogEntry] for the package created operation.
  ///
  /// NOTE: rate limit check must happen outside of the transaction.
  factory AuditLogEntry.packageCreated({
    required AuthenticatedAgent uploader,
    required String package,
    required DateTime created,
    String? publisherId,
  }) {
    return AuditLogEntry._init()
      ..created = created
      ..kind = AuditLogRecordKind.packageCreated
      ..agent = uploader.agentId
      ..summary = _summaryForPublishing(
        uploader: uploader,
        package: package,
        publisherId: publisherId,
      )
      ..data = {
        'package': package,
        if (uploader.email != null) 'email': uploader.email,
        if (publisherId != null) 'publisherId': publisherId,
        ..._dataForPublishing(uploader: uploader),
      }
      ..users = [if (uploader is AuthenticatedUser) uploader.user.userId]
      ..packages = [package]
      ..packageVersions = []
      ..publishers = [if (publisherId != null) publisherId];
  }

  /// Returns [AuditLogEntry] for the package published operation.
  ///
  /// NOTE: rate limit check must happen outside of the transaction.
  factory AuditLogEntry.packagePublished({
    required AuthenticatedAgent uploader,
    required String package,
    required String version,
    required DateTime created,
    String? publisherId,
  }) {
    return AuditLogEntry()
      ..id = createUuid()
      ..created = created
      ..expires = auditLogRecordExpiresInFarFuture
      ..kind = AuditLogRecordKind.packagePublished
      ..agent = uploader.agentId
      ..summary = _summaryForPublishing(
        uploader: uploader,
        package: package,
        version: version,
        publisherId: publisherId,
      )
      ..data = {
        'package': package,
        'version': version,
        if (uploader.email != null) 'email': uploader.email,
        if (publisherId != null) 'publisherId': publisherId,
        ..._dataForPublishing(uploader: uploader),
      }
      ..users = [if (uploader is AuthenticatedUser) uploader.user.userId]
      ..packages = [package]
      ..packageVersions = ['$package/$version']
      ..publishers = [if (publisherId != null) publisherId];
  }

  /// Returns [AuditLogEntry] for the package option updated operation.
  ///
  /// Throws [RateLimitException] when the configured rate limit is reached.
  static Future<AuditLogEntry> packageTransferred({
    required String userId,
    required String? userEmail,
    required String package,
    required String? fromPublisherId,
    required String toPublisherId,
  }) {
    return _checkRateLimit(
      AuditLogEntry._init()
        ..kind = AuditLogRecordKind.packageTransferred
        ..agent = userId
        ..summary = [
          'Package `$package` ',
          if (fromPublisherId != null) 'from `$fromPublisherId` ',
          'was transferred to publisher `$toPublisherId` ',
          'by `$userEmail`.',
        ].join()
        ..data = {
          'package': package,
          if (fromPublisherId != null) 'fromPublisherId': fromPublisherId,
          'toPublisherId': toPublisherId,
          'user': userEmail,
        }
        ..users = [userId]
        ..packages = [package]
        ..packageVersions = []
        ..publishers = [
          if (fromPublisherId != null) fromPublisherId,
          toPublisherId,
        ],
    );
  }

  /// Returns [AuditLogEntry] for the package removed from publisher operation.
  ///
  /// Throws [RateLimitException] when the configured rate limit is reached.
  static Future<AuditLogEntry> packageRemovedFromPublisher({
    required String package,
    required String fromPublisherId,
  }) {
    // For now this is always done as an administrative action, so we hardcode
    // the email.
    return _checkRateLimit(
      AuditLogEntry._init()
        ..kind = AuditLogRecordKind.packageRemovedFromPublisher
        ..agent = KnownAgents.pubSupport
        ..summary = [
          'Package `$package` ',
          'was removed from `$fromPublisherId` ',
          'by `${KnownAgents.pubSupport}`.',
        ].join()
        ..data = {
          'package': package,
          'fromPublisherId': fromPublisherId,
          'user': KnownAgents.pubSupport,
        }
        ..users = []
        ..packages = [package]
        ..packageVersions = []
        ..publishers = [fromPublisherId],
    );
  }

  /// Returns [AuditLogEntry] for the publisher contact invite accepted operation.
  ///
  /// Throws [RateLimitException] when the configured rate limit is reached.
  static Future<AuditLogEntry> publisherContactInviteAccepted({
    required String userId,
    required String? userEmail,
    required String publisherId,
    required String contactEmail,
  }) {
    return _checkRateLimit(
      AuditLogEntry._init()
        ..kind = AuditLogRecordKind.publisherContactInviteAccepted
        ..agent = userId
        ..summary = [
          '`$userEmail` accepted `$contactEmail` ',
          'to be contact email for publisher `$publisherId`.',
        ].join()
        ..data = {
          'publisherId': publisherId,
          'contactEmail': contactEmail,
          'user': userEmail,
        }
        ..users = [userId]
        ..packages = []
        ..packageVersions = []
        ..publishers = [publisherId],
    );
  }

  /// Returns [AuditLogEntry] for the publisher contact invited operation.
  ///
  /// Throws [RateLimitException] when the configured rate limit is reached.
  static Future<AuditLogEntry> publisherContactInvited({
    required String userId,
    required String? userEmail,
    required String publisherId,
    required String contactEmail,
  }) {
    return _checkRateLimit(
      AuditLogEntry._init()
        ..kind = AuditLogRecordKind.publisherContactInvited
        ..agent = userId
        ..summary = [
          '`$userEmail` invited `$contactEmail` ',
          'to be contact email for publisher `$publisherId`.',
        ].join()
        ..data = {
          'publisherId': publisherId,
          'contactEmail': contactEmail,
          'user': userEmail,
        }
        ..users = [userId]
        ..packages = []
        ..packageVersions = []
        ..publishers = [publisherId],
    );
  }

  /// Returns [AuditLogEntry] for the publisher contact invite expired operation.
  ///
  /// Throws [RateLimitException] when the configured rate limit is reached.
  static Future<AuditLogEntry> publisherContactInviteExpired({
    required String? fromAgent,
    required String publisherId,
    required String contactEmail,
  }) {
    final fromUserId = fromAgent != null && looksLikeUserId(fromAgent)
        ? fromAgent
        : null;
    return _checkRateLimit(
      AuditLogEntry._init()
        ..kind = AuditLogRecordKind.publisherContactInviteExpired
        ..agent = KnownAgents.pubSupport
        ..summary =
            'Contact invite for publisher `$publisherId` expired, '
            '`$contactEmail` did not respond.'
        ..data = {
          if (fromUserId != null) 'fromUserId': fromUserId,
          'publisherId': publisherId,
          'contactEmail': contactEmail,
        }
        ..users = [if (fromUserId != null) fromUserId]
        ..packages = []
        ..packageVersions = []
        ..publishers = [publisherId],
    );
  }

  /// Returns [AuditLogEntry] for the publisher contact invite rejected operation.
  ///
  /// Throws [RateLimitException] when the configured rate limit is reached.
  static Future<AuditLogEntry> publisherContactInviteRejected({
    required String? fromAgent,
    required String publisherId,
    required String contactEmail,

    /// Optional, in the future we may allow invite rejection without sign-in.
    required String? userId,
    required String? userEmail,
  }) {
    final fromUserId = fromAgent != null && looksLikeUserId(fromAgent)
        ? fromAgent
        : null;
    final summary = (userEmail == null || userEmail == contactEmail)
        ? '`$contactEmail` rejected contact invite for publisher `$publisherId`.'
        : '`$userEmail` rejected contact invite of `$contactEmail` for publisher `$publisherId`.';
    return _checkRateLimit(
      AuditLogEntry._init()
        ..kind = AuditLogRecordKind.publisherContactInviteRejected
        ..agent = userId ?? KnownAgents.pubSupport
        ..summary = summary
        ..data = {
          if (fromUserId != null) 'fromUserId': fromUserId,
          'publisherId': publisherId,
          'contactEmail': contactEmail,
          if (userId != null) 'userId': userId,
          if (userEmail != null) 'userEmail': userEmail,
        }
        ..users = [
          if (fromUserId != null) fromUserId,
          if (userId != null) userId,
        ]
        ..packages = []
        ..packageVersions = []
        ..publishers = [publisherId],
    );
  }

  /// Returns [AuditLogEntry] for the publisher created operation.
  ///
  /// Throws [RateLimitException] when the configured rate limit is reached.
  static Future<AuditLogEntry> publisherCreated({
    required String userId,
    required String? userEmail,
    required String publisherId,
  }) {
    return _checkRateLimit(
      AuditLogEntry._init()
        ..kind = AuditLogRecordKind.publisherCreated
        ..agent = userId
        ..summary = '`$userEmail` created publisher `$publisherId`.'
        ..data = {'publisherId': publisherId, 'user': userEmail}
        ..users = [userId]
        ..packages = []
        ..packageVersions = []
        ..publishers = [publisherId],
    );
  }

  /// Returns [AuditLogEntry] for the publisher member invited operation.
  ///
  /// Throws [RateLimitException] when the configured rate limit is reached.
  static Future<AuditLogEntry> publisherMemberInvited({
    required AuthenticatedAgent agent,
    required String publisherId,
    required String memberEmail,
  }) {
    return _checkRateLimit(
      AuditLogEntry._init()
        ..kind = AuditLogRecordKind.publisherMemberInvited
        ..agent = agent.agentId
        ..summary = [
          '`${agent.displayId}` invited `$memberEmail` ',
          'to be a member for publisher `$publisherId`.',
        ].join()
        ..data = {
          'publisherId': publisherId,
          'memberEmail': memberEmail,
          if (agent.email != null) 'email': agent.email,
        }
        ..users = [if (agent is AuthenticatedUser) agent.userId]
        ..packages = []
        ..packageVersions = []
        ..publishers = [publisherId],
    );
  }

  /// Returns [AuditLogEntry] for the publisher member invite accepted operation.
  ///
  /// Throws [RateLimitException] when the configured rate limit is reached.
  static Future<AuditLogEntry> publisherMemberInviteAccepted({
    required String userId,
    required String? userEmail,
    required String publisherId,
  }) {
    return _checkRateLimit(
      AuditLogEntry._init()
        ..kind = AuditLogRecordKind.publisherMemberInviteAccepted
        ..agent = userId
        ..summary =
            '`$userEmail` accepted member invite for publisher `$publisherId`.'
        ..data = {'publisherId': publisherId, 'user': userEmail}
        ..users = [userId]
        ..packages = []
        ..packageVersions = []
        ..publishers = [publisherId],
    );
  }

  /// Returns [AuditLogEntry] for the publisher member invite expired operation.
  ///
  /// Throws [RateLimitException] when the configured rate limit is reached.
  static Future<AuditLogEntry> publisherMemberInviteExpired({
    required String? fromAgent,
    required String publisherId,
    required String memberEmail,
  }) {
    final fromUserId = fromAgent != null && looksLikeUserId(fromAgent)
        ? fromAgent
        : null;
    return _checkRateLimit(
      AuditLogEntry._init()
        ..kind = AuditLogRecordKind.publisherMemberInviteExpired
        ..agent = KnownAgents.pubSupport
        ..summary =
            'Member invite for publisher `$publisherId` expired, '
            '`$memberEmail` did not respond.'
        ..data = {
          if (fromUserId != null) 'fromUserId': fromUserId,
          'publisherId': publisherId,
          'memberEmail': memberEmail,
        }
        ..users = [if (fromUserId != null) fromUserId]
        ..packages = []
        ..packageVersions = []
        ..publishers = [publisherId],
    );
  }

  /// Returns [AuditLogEntry] for the publisher member invite rejected operation.
  ///
  /// Throws [RateLimitException] when the configured rate limit is reached.
  static Future<AuditLogEntry> publisherMemberInviteRejected({
    required String? fromAgent,
    required String publisherId,
    required String memberEmail,

    /// Optional, in the future we may allow invite rejection without sign-in.
    required String? userId,
  }) {
    final fromUserId = fromAgent != null && looksLikeUserId(fromAgent)
        ? fromAgent
        : null;
    return _checkRateLimit(
      AuditLogEntry._init()
        ..kind = AuditLogRecordKind.publisherMemberInviteRejected
        ..agent = userId ?? KnownAgents.pubSupport
        ..summary =
            '`$memberEmail` rejected member invite for publisher `$publisherId`.'
        ..data = {
          if (fromUserId != null) 'fromUserId': fromUserId,
          'publisherId': publisherId,
          'memberEmail': memberEmail,
          if (userId != null) 'userId': userId,
        }
        ..users = [
          if (fromUserId != null) fromUserId,
          if (userId != null) userId,
        ]
        ..packages = []
        ..packageVersions = []
        ..publishers = [publisherId],
    );
  }

  /// Returns [AuditLogEntry] for the publisher member removed operation.
  ///
  /// Throws [RateLimitException] when the configured rate limit is reached.
  static Future<AuditLogEntry> publisherMemberRemoved({
    required String activeUserId,
    required String? activeUserEmail,
    required String publisherId,
    required String memberToRemoveId,
    required String? memberToRemoveEmail,
  }) {
    return _checkRateLimit(
      AuditLogEntry._init()
        ..kind = AuditLogRecordKind.publisherMemberRemoved
        ..agent = activeUserId
        ..summary = [
          '`$activeUserEmail` removed `$memberToRemoveEmail` ',
          'from publisher `$publisherId`.',
        ].join()
        ..data = {
          'publisherId': publisherId,
          'memberEmail': memberToRemoveEmail,
          'user': activeUserEmail,
        }
        ..users = [activeUserId, memberToRemoveId]
        ..packages = []
        ..packageVersions = []
        ..publishers = [publisherId],
    );
  }

  /// Returns [AuditLogEntry] for the publisher updated operation.
  ///
  /// Throws [RateLimitException] when the configured rate limit is reached.
  static Future<AuditLogEntry> publisherUpdated({
    required String userId,
    required String? userEmail,
    required String publisherId,
  }) {
    return _checkRateLimit(
      AuditLogEntry._init()
        ..kind = AuditLogRecordKind.publisherUpdated
        ..agent = userId
        ..summary = '`$userEmail` updated publisher `$publisherId`.'
        ..data = {'publisherId': publisherId, 'user': userEmail}
        ..users = [userId]
        ..packages = []
        ..packageVersions = []
        ..publishers = [publisherId],
    );
  }

  /// Returns [AuditLogEntry] for the package uploader added operation.
  ///
  /// Throws [RateLimitException] when the configured rate limit is reached.
  static Future<AuditLogEntry> uploaderAdded({
    required String activeUserId,
    required String? activeUserEmail,
    required String package,
    required String uploaderUserId,
    required String? uploaderUserEmail,
  }) {
    return _checkRateLimit(
      AuditLogEntry._init()
        ..kind = AuditLogRecordKind.uploaderAdded
        ..agent = activeUserId
        ..summary = [
          '`$activeUserEmail` added `$uploaderUserEmail` ',
          'to the uploaders of package `$package`.',
        ].join()
        ..data = {
          'package': package,
          'uploaderEmail': uploaderUserEmail,
          'user': activeUserEmail,
        }
        ..users = [activeUserId, uploaderUserId]
        ..packages = [package]
        ..packageVersions = []
        ..publishers = [],
    );
  }

  /// Returns [AuditLogEntry] for the package uploader invited operation.
  ///
  /// Throws [RateLimitException] when the configured rate limit is reached.
  static Future<AuditLogEntry> uploaderInvited({
    required AuthenticatedAgent agent,
    required String package,
    required String uploaderEmail,
  }) {
    return _checkRateLimit(
      AuditLogEntry._init()
        ..kind = AuditLogRecordKind.uploaderInvited
        ..agent = agent.agentId
        ..summary = [
          '`${agent.displayId}` invited `$uploaderEmail` ',
          'to be an uploader for package `$package`.',
        ].join()
        ..data = {
          'package': package,
          'uploaderEmail': uploaderEmail,
          if (agent.email != null) 'email': agent.email,
        }
        ..users = [if (agent is AuthenticatedUser) agent.userId]
        ..packages = [package]
        ..packageVersions = []
        ..publishers = [],
    );
  }

  /// Returns [AuditLogEntry] for the package uploader invite accepted operation.
  ///
  /// Throws [RateLimitException] when the configured rate limit is reached.
  static Future<AuditLogEntry> uploaderInviteAccepted({
    required String userId,
    required String? userEmail,
    required String package,
  }) {
    return _checkRateLimit(
      AuditLogEntry._init()
        ..kind = AuditLogRecordKind.uploaderInviteAccepted
        ..agent = userId
        ..summary = [
          '`$userEmail` accepted uploader invite for package `$package`.',
        ].join()
        ..data = {'package': package, 'user': userEmail}
        ..users = [userId]
        ..packages = [package]
        ..packageVersions = []
        ..publishers = [],
    );
  }

  /// Returns [AuditLogEntry] for the package uploader invite expired operation.
  ///
  /// Throws [RateLimitException] when the configured rate limit is reached.
  static Future<AuditLogEntry> uploaderInviteExpired({
    required String? fromAgent,
    required String package,
    required String uploaderEmail,
  }) {
    final fromUserId = fromAgent != null && looksLikeUserId(fromAgent)
        ? fromAgent
        : null;
    return _checkRateLimit(
      AuditLogEntry._init()
        ..kind = AuditLogRecordKind.uploaderInviteExpired
        ..agent = KnownAgents.pubSupport
        ..summary =
            'Uploader invite for package `$package` expired, '
            '`$uploaderEmail` did not respond.'
        ..data = {
          if (fromUserId != null) 'fromUserId': fromUserId,
          'package': package,
          'uploaderEmail': uploaderEmail,
        }
        ..users = [if (fromUserId != null) fromUserId]
        ..packages = [package]
        ..packageVersions = []
        ..publishers = [],
    );
  }

  /// Returns [AuditLogEntry] for the package uploader invite rejected operation.
  ///
  /// Throws [RateLimitException] when the configured rate limit is reached.
  static Future<AuditLogEntry> uploaderInviteRejected({
    required String? fromAgent,
    required String package,
    required String uploaderEmail,

    /// Optional, in the future we may allow invite rejection without sign-in.
    required String? userId,
  }) {
    final fromUserId = fromAgent != null && looksLikeUserId(fromAgent)
        ? fromAgent
        : null;
    return _checkRateLimit(
      AuditLogEntry._init()
        ..kind = AuditLogRecordKind.uploaderInviteRejected
        ..agent = userId ?? KnownAgents.pubSupport
        ..summary =
            '`$uploaderEmail` rejected uploader invite for package `$package`.'
        ..data = {
          if (fromUserId != null) 'fromUserId': fromUserId,
          'package': package,
          'uploaderEmail': uploaderEmail,
          if (userId != null) 'userId': userId,
        }
        ..users = [
          if (fromUserId != null) fromUserId,
          if (userId != null) userId,
        ]
        ..packages = [package]
        ..packageVersions = []
        ..publishers = [],
    );
  }

  /// Returns [AuditLogEntry] for the package uploader removed operation.
  ///
  /// Throws [RateLimitException] when the configured rate limit is reached.
  static Future<AuditLogEntry> uploaderRemoved({
    required AuthenticatedAgent agent,
    required String package,
    required String uploaderUserId,
    required String? uploaderUserEmail,
  }) {
    return _checkRateLimit(
      AuditLogEntry._init()
        ..kind = AuditLogRecordKind.uploaderRemoved
        ..agent = agent.agentId
        ..summary = [
          '`${agent.displayId}` removed `$uploaderUserEmail` ',
          'from the uploaders of package `$package`.',
        ].join()
        ..data = {
          'package': package,
          'uploaderEmail': uploaderUserEmail,
          if (agent.email != null) 'email': agent.email,
        }
        ..users = [if (agent is AuthenticatedUser) agent.userId, uploaderUserId]
        ..packages = [package]
        ..packageVersions = []
        ..publishers = [],
    );
  }
}

abstract class AuditLogRecordKind {
  /// Event that a package was updated with new options
  static const packageOptionsUpdated = 'package-options-updated';

  /// Event that a package was updated with new automated publishing config.
  static const packagePublicationAutomationUpdated =
      'package-publication-automation-updated';

  /// Event that a package version was updated with new options
  static const packageVersionOptionsUpdated = 'package-version-options-updated';

  /// Event that a new package was created. This event is created alongside the
  /// [packagePublished] event, but is only kept until the default expiry period
  /// (to enforce rate limits).
  static const packageCreated = 'package-created';

  /// Event that a package was published.
  ///
  /// This can be an entirely new package or just a new version to an existing package.
  static const packagePublished = 'package-published';

  /// Event that a package has transferred to a (new) publisher.
  static const packageTransferred = 'package-transferred';

  /// Event that a package has been removed from a publisher.
  static const packageRemovedFromPublisher = 'package-removed-from-publisher';

  /// Event that a package administrator requested deletion of a package or
  /// specific versions.
  static const packageDeletionRequested = 'package-deletion-requested';

  /// Event that a package administrator withdrew a pending deletion request.
  static const packageDeletionRequestWithdrawn =
      'package-deletion-request-withdrawn';

  /// Event that a package deletion request was fulfilled by support.
  static const packageDeletionRequestFulfilled =
      'package-deletion-request-fulfilled';

  /// Event that a package deletion request was rejected by support.
  static const packageDeletionRequestRejected =
      'package-deletion-request-rejected';

  /// Event that an e-mail was invited to be a publisher contact.
  static const publisherContactInvited = 'publisher-contact-invited';

  /// Event that an e-mail consent was accepted to become a publisher contact.
  static const publisherContactInviteAccepted =
      'publisher-contact-invite-accepted';

  /// Event that a publisher contact invite expired.
  static const publisherContactInviteExpired =
      'publisher-contact-invite-expired';

  /// Event that a user has rejected the invite to use email as contact of a publisher.
  static const publisherContactInviteRejected =
      'publisher-contact-invite-rejected';

  /// Event that a publisher was created.
  static const publisherCreated = 'publisher-created';

  /// Event that an e-mail was invited to be a publisher member.
  static const publisherMemberInvited = 'publisher-member-invited';

  /// Event that a user has accepted the invite to become member of a publisher.
  static const publisherMemberInviteAccepted =
      'publisher-member-invite-accepted';

  /// Event that a publisher member invite expired.
  static const publisherMemberInviteExpired = 'publisher-member-invite-expired';

  /// Event that a user has rejected the invite to become member of a publisher.
  static const publisherMemberInviteRejected =
      'publisher-member-invite-rejected';

  /// Event that a publisher member was removed.
  static const publisherMemberRemoved = 'publisher-member-removed';

  /// Event that a publisher was updated.
  static const publisherUpdated = 'publisher-updated';

  /// Event that an uploader was added to a package (by an admin).
  static const uploaderAdded = 'uploader-added';

  /// Event that an uploader was invited to a package.
  static const uploaderInvited = 'uploader-invited';

  /// Event that an uploader accepted the invite for a package.
  static const uploaderInviteAccepted = 'uploader-invite-accepted';

  /// Event that an uploader invite expired.
  static const uploaderInviteExpired = 'uploader-invite-expired';

  /// Event that an uploader rejected the invite for a package.
  static const uploaderInviteRejected = 'uploader-invite-rejected';

  /// Event that an uploader was removed from a package.
  static const uploaderRemoved = 'uploader-removed';
}

Future<AuditLogEntry> _checkRateLimit(AuditLogEntry record) async {
  await verifyAuditLogRecordRateLimits(record);
  return record;
}
