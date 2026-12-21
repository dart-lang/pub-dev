// Copyright (c) 2019, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:json_annotation/json_annotation.dart';

part 'models.g.dart';

/// The type of the package lists of a publisher.
enum PublisherPackagesPageKind { listed, unlisted }

/// Values for the role of a publisher member.
abstract class PublisherMemberRole {
  /// Administrator of the publisher.
  static const String admin = 'admin';

  /// All the allowed values.
  static const values = <String>[admin];
}

@JsonSerializable()
class PublisherPage {
  final List<PublisherSummary>? publishers;

  PublisherPage({required this.publishers});

  factory PublisherPage.fromJson(Map<String, dynamic> json) =>
      _$PublisherPageFromJson(json);
  Map<String, dynamic> toJson() => _$PublisherPageToJson(this);
}

@JsonSerializable()
class PublisherSummary {
  final String publisherId;
  final DateTime created;

  PublisherSummary({required this.publisherId, required this.created});

  factory PublisherSummary.fromJson(Map<String, dynamic> json) =>
      _$PublisherSummaryFromJson(json);
  Map<String, dynamic> toJson() => _$PublisherSummaryToJson(this);
}

String defaultPublisherWebsite(String domain) => 'https://$domain/';

/// The visibility / availability status of a publisher.
enum PublisherStatus {
  missing,
  abandoned,
  moderated,
  active;

  /// Whether the publisher is listed on the listing page or has its own page visible.
  bool get isVisible => this == active || this == abandoned;
}
