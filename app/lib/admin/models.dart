// Copyright (c) 2024, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:clock/clock.dart';
import 'package:pub_dev/publisher/backend.dart';
import 'package:pub_dev/service/email/email_templates.dart';
import 'package:pub_dev/shared/utils.dart';
import 'package:pub_package_reader/pub_package_reader.dart';

import '../shared/datastore.dart' as db;
import '../shared/urls.dart' as urls;

/// Legacy Datastore entity, no longer written or read.
///
/// TODO: remove after the Datastore entities have been deleted by
/// `backfill_new_fields`.
@db.Kind(name: 'ModerationCase', idType: db.IdType.String)
class ModerationCase extends db.Model<String> {
  /// Generates a short case id like `<yyyy><mm><dd>I0123456789`.
  static String generateCaseId({DateTime? now}) {
    now ??= clock.now();
    return '${now.toIso8601String().split('T').first.replaceAll('-', '')}'
        'I'
        '${createUuid().split('-').join('').substring(0, 10)}';
  }
}

abstract class ModerationSource {
  static const externalNotification = 'external-notification';
  static const trustedFlagger = 'trusted-flagger';
  static const authorities = 'authorities';
  static const legalReferral = 'legal-referral';
  static const automatedDetection = 'automated-detection';

  static const _values = [
    externalNotification,
    trustedFlagger,
    authorities,
    legalReferral,
    automatedDetection,
  ];
  static bool isValidSource(String value) => _values.contains(value);
}

abstract class ModerationKind {
  static const notification = 'notification';
  static const appeal = 'appeal';

  static const _values = [notification, appeal];
  static bool isValidKind(String value) => _values.contains(value);
}

abstract class ModerationStatus {
  static const pending = 'pending';
  static const noAction = 'no-action';
  static const moderationApplied = 'moderation-applied';
  static const noActionUpheld = 'no-action-upheld';
  static const noActionReverted = 'no-action-reverted';
  static const moderationUpheld = 'moderation-upheld';
  static const moderationReverted = 'moderation-reverted';

  static const resolveValues = [
    noAction,
    moderationApplied,
    noActionUpheld,
    noActionReverted,
    moderationUpheld,
    moderationReverted,
  ];
  static const _values = [pending, ...resolveValues];

  static bool isValidStatus(String value) => _values.contains(value);
  static bool wasModerationApplied(String value) =>
      value == ModerationStatus.moderationApplied ||
      value == ModerationStatus.noActionReverted;
}

abstract class ModerationGrounds {
  static const none = 'none';
  static const illegal = 'illegal';
  static const policy = 'policy';

  static final resolveValues = [illegal, policy];
}

abstract class ModerationViolation {
  static const none = 'none';
  static const animalWelfare = 'animal_welfare';
  static const dataProtectionAndPrivacyViolations =
      'data_protection_and_privacy_violations';
  static const illegalAndHatefulSpeech = 'illegal_or_harmful_speech';
  static const intellectualPropertyInfringements =
      'intellectual_property_infringements';
  static const negativeEffectsOnCivicDiscourseOrElections =
      'negative_effects_on_civic_discourse_or_elections';
  static const nonConsensualBehavior = 'non_consensual_behaviour';
  static const pornographyOrSexualizedContent =
      'pornography_or_sexualized_content';
  static const protectionOfMinors = 'protection_of_minors';
  static const riskForPublicSecurity = 'risk_for_public_security';
  static const scamsAndFraud = 'scams_and_fraud';
  static const selfHarm = 'self_harm';
  static const scopeOfPlatformService = 'scope_of_platform_service';
  static const unsafeAndIllegalProducts = 'unsafe_and_illegal_products';
  static const violence = 'violence';

  static const violationValues = [
    animalWelfare,
    dataProtectionAndPrivacyViolations,
    illegalAndHatefulSpeech,
    intellectualPropertyInfringements,
    negativeEffectsOnCivicDiscourseOrElections,
    nonConsensualBehavior,
    pornographyOrSexualizedContent,
    protectionOfMinors,
    riskForPublicSecurity,
    scamsAndFraud,
    selfHarm,
    scopeOfPlatformService,
    unsafeAndIllegalProducts,
    violence,
  ];
}

/// Describes the parsed structure of a `ModerationCaseRow.subject`
/// (or the same as URL parameter).
class ModerationSubject {
  /// The kind of moderation as described by [ModerationSubjectKind], one of:
  ///
  /// - package
  /// - package-version
  /// - publisher
  /// - user
  final String kind;

  /// The local name part of the subject, may be a composite, one of:
  ///
  /// - `<package>`
  /// - `<package>/<version>`
  /// - `<publisherId>`
  /// - `<email>`
  final String localName;

  /// The package name of the subject (if not a publisher, or user).
  final String? package;

  /// The package version of the subject (if the version was specified).
  final String? version;

  /// The publisher id (if not a package or package/version, or user).
  final String? publisherId;

  /// The email address of the user (if not a package or publisher).
  final String? email;

  ModerationSubject._({
    required this.kind,
    required this.localName,
    this.package,
    this.version,
    this.publisherId,
    this.email,
  });

  factory ModerationSubject.package(String package, [String? version]) {
    return ModerationSubject._(
      kind: version == null
          ? ModerationSubjectKind.package
          : ModerationSubjectKind.packageVersion,
      localName: [package, if (version != null) version].join('/'),
      package: package,
      version: version,
    );
  }

  factory ModerationSubject.publisher(String publisherId) {
    return ModerationSubject._(
      kind: ModerationSubjectKind.publisher,
      localName: publisherId,
      publisherId: publisherId,
    );
  }

  factory ModerationSubject.user(String email) {
    return ModerationSubject._(
      kind: ModerationSubjectKind.user,
      localName: email,
      email: email,
    );
  }

  /// Tries to parse subject [value] and returns a [ModerationSubject]
  /// if it is recognized, or `null` if the format is not recognizable.
  static ModerationSubject? tryParse(String value) {
    final parts = value.split(':');
    if (parts.length != 2) {
      return null;
    }
    if (parts.any((p) => p.isEmpty || p.trim() != p)) {
      return null;
    }
    final kind = parts.first;
    switch (kind) {
      case ModerationSubjectKind.package:
        final package = parts[1];
        if (package.length > maxPackageNameLength) {
          return null;
        }
        return ModerationSubject._(
          kind: kind,
          localName: package,
          package: package,
        );
      case ModerationSubjectKind.packageVersion:
        final localName = parts[1];
        final pvParts = localName.split('/');
        if (pvParts.length != 2) {
          return null;
        }
        final package = pvParts.first;
        final version = pvParts[1];
        if (package.length > maxPackageNameLength ||
            version.length > maxPackageVersionLength) {
          return null;
        }
        return ModerationSubject._(
          kind: kind,
          localName: localName,
          package: package,
          version: version,
        );
      case ModerationSubjectKind.publisher:
        final publisherId = parts[1];
        if (publisherId.isEmpty || publisherId.length > maxPublisherIdLength) {
          return null;
        }
        return ModerationSubject._(
          kind: kind,
          localName: publisherId,
          publisherId: publisherId,
        );
      case ModerationSubjectKind.user:
        final email = parts[1];
        if (!looksLikeEmail(email)) {
          return null;
        }
        return ModerationSubject._(kind: kind, localName: email, email: email);
      default:
        return null;
    }
  }

  late final fqn = '$kind:$localName';
  bool get isPackage => package != null;
  bool get isPublisher => publisherId != null;
  bool get isUser => email != null;

  late final canonicalUrl = () {
    if (isPackage) {
      return urls.pkgPageUrl(package!, version: version, includeHost: true);
    }
    if (isPublisher) {
      return urls.publisherUrl(publisherId!, includeHost: true);
    }
    if (isUser) {
      return email!;
    }
    throw UnimplementedError('Unknown subject kind: "$fqn"');
  }();
}

class ModerationSubjectKind {
  static const package = 'package';
  static const packageVersion = 'package-version';
  static const publisher = 'publisher';
  static const user = 'user';
}

enum ModerationAction { apply, revert }
