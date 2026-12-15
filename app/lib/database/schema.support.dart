// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

part of 'schema.dart';

/// An authenticated request submitted to `support@pub.dev` for review and
/// execution by a site administrator (for example, deleting a package or
/// retracting a version after the self-service window).
///
/// Free-text reasons are sent only by email to `support@pub.dev` and are not
/// stored in this table.
@PrimaryKey(['id'])
@Index(name: 'kindStatus', fields: ['kind', 'status'])
@Index(name: 'subjectKindStatus', fields: ['subject', 'kind', 'status'])
abstract final class SupportRequest extends Row {
  /// UUIDv4 identifier, also used as the local part of the `Message-ID` header
  /// on the email sent to `support@pub.dev`.
  String get id;

  /// One of the [SupportRequestKind] values.
  String get kind;

  /// Fully qualified target of the request (for example, `package:<package>` or
  /// `publisher:<publisherId>`), matching the `ModerationCaseRow.subject`
  /// convention.
  ///
  /// Intentionally not a foreign key so records survive target removal until
  /// [expiresAt]. Must not store email addresses; if a user-scoped kind is
  /// added, use `User.userId` and update user merge and deletion handling.
  String get subject;

  /// The `User.userId` of the authenticated user who submitted the request.
  @Index.field()
  String get requestedByUserId;

  /// Kind-specific structured payload as a JSON object.
  ///
  /// Must not store free-text reasons, user email addresses, or other
  /// unindexed personal data.
  JsonValue get dataJson;

  /// One of the [SupportRequestStatus] values.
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

/// Supported `kind` values for [SupportRequest].
abstract final class SupportRequestKind {
  /// Request to delete a package or a subset of its versions.
  static const packageDeletion = 'package-deletion';
}

/// Lifecycle `status` values for [SupportRequest].
abstract final class SupportRequestStatus {
  /// Awaiting review by `support@pub.dev`.
  static const pending = 'pending';

  /// Approved and applied by a site administrator.
  static const fulfilled = 'fulfilled';

  /// Declined by a site administrator.
  static const rejected = 'rejected';

  /// Cancelled by an authorized user before fulfillment.
  static const withdrawn = 'withdrawn';

  /// All supported status values.
  static const values = <String>[pending, fulfilled, rejected, withdrawn];
}

/// Convenience helpers on [SupportRequest].
extension SupportRequestExt on SupportRequest {
  /// Whether this request has expired as of [timestamp].
  bool isExpiredAt(DateTime timestamp) => !expiresAt.isAfter(timestamp);
}
