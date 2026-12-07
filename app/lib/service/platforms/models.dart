// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';
import 'dart:io';

import 'package:_pub_shared/search/tags.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:logging/logging.dart';
import 'package:path/path.dart' as p;
import 'package:pub_dev/frontend/static_files.dart';
import 'package:yaml/yaml.dart';

part 'models.g.dart';

final _log = Logger('platforms');

final registeredPlatforms = () {
  try {
    final f = File(p.join(resolveAppDir(), '../doc/platforms.yaml'));
    return RegisteredPlatformsFileContent.fromYaml(f.readAsStringSync());
  } on Exception catch (e, st) {
    _log.shout('failed to load doc/platforms.yaml', e, st);

    return RegisteredPlatformsFileContent(platforms: <RegisteredPlatform>[]);
  }
}();

@JsonSerializable(
  checked: true,
  explicitToJson: true,
  disallowUnrecognizedKeys: true,
)
final class RegisteredPlatformsFileContent {
  final List<RegisteredPlatform> platforms;

  RegisteredPlatformsFileContent({required List<RegisteredPlatform> platforms})
    : platforms = List.unmodifiable(platforms) {
    final seen = <String>{};
    for (final entry in this.platforms) {
      if (!isValidPlatformKey(entry.platform)) {
        throw FormatException(
          '"${entry.platform}" must match ^[a-z][a-z0-9_-]*\$.',
        );
      }
      if (PlatformTagValue.values.contains(entry.platform)) {
        throw FormatException(
          '"${entry.platform}" collides with a built-in platform.',
        );
      }
      if (!seen.add(entry.platform)) {
        throw FormatException('"${entry.platform}" is listed more than once.');
      }
      if (entry.displayName.trim().isEmpty) {
        throw FormatException(
          '"${entry.platform}" must have a non-empty displayName.',
        );
      }
      final homepageUri = Uri.tryParse(entry.homepage);
      if (homepageUri == null ||
          homepageUri.scheme != 'https' ||
          homepageUri.host.isEmpty) {
        throw FormatException(
          '"${entry.platform}" must have a valid https:// homepage URL '
          '("${entry.homepage}").',
        );
      }
    }
  }

  factory RegisteredPlatformsFileContent.fromJson(Map<String, Object?> json) =>
      _$RegisteredPlatformsFileContentFromJson(json);

  factory RegisteredPlatformsFileContent.fromYaml(String content) {
    final parsed = loadYaml(content);
    if (parsed is! Map) {
      throw FormatException('Expected a YAML map in doc/platforms.yaml.');
    }
    return RegisteredPlatformsFileContent.fromJson(
      json.decode(json.encode(parsed)) as Map<String, Object?>,
    );
  }

  Map<String, Object?> toJson() => _$RegisteredPlatformsFileContentToJson(this);

  late final Map<String, RegisteredPlatform> asMap = {
    for (final entry in platforms) entry.platform: entry,
  };

  /// Built-in and registered platform keys allowed in `platform:<key>` search.
  late final Set<String> allSearchablePlatforms = {
    ...PlatformTagValue.values,
    ...asMap.keys,
  };

  /// Built-in and registered `platform:<key>` tags indexed for search.
  late final Set<String> allSearchablePlatformTags = {
    for (final key in allSearchablePlatforms) PlatformTag.platformTag(key),
  };

  /// Whether [tag] should be retained in the search index.
  ///
  /// Non-`platform:` tags always pass through; `platform:<key>` tags are kept
  /// only for built-in platforms and platforms registered in `doc/platforms.yaml`.
  bool isIndexedTag(String tag) =>
      !tag.startsWith('platform:') || allSearchablePlatformTags.contains(tag);
}

@JsonSerializable(
  checked: true,
  explicitToJson: true,
  disallowUnrecognizedKeys: true,
)
final class RegisteredPlatform {
  final String platform;
  final String displayName;
  final String homepage;
  final bool featured;

  RegisteredPlatform({
    required this.platform,
    required this.displayName,
    required this.homepage,
    this.featured = false,
  });

  factory RegisteredPlatform.fromJson(Map<String, Object?> json) =>
      _$RegisteredPlatformFromJson(json);

  Map<String, Object?> toJson() => _$RegisteredPlatformToJson(this);
}
