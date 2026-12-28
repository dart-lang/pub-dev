// Copyright (c) 2021, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:yaml/yaml.dart';

import '../pub_package_reader.dart' show ArchiveIssue;

const _validPlatformKeyPattern = r'^[a-z][a-z0-9_]*$';
final _validPlatformKeyRegExp = RegExp(_validPlatformKeyPattern);

bool _isValidPlatformKey(Object? key) =>
    key is String && _validPlatformKeyRegExp.hasMatch(key);

ArchiveIssue _invalidPlatformKeyIssue(String section, Object? key) =>
    ArchiveIssue(
      'Unsupported platform key in `$section`: `$key`. '
      'Platform keys must match `$_validPlatformKeyPattern`.',
    );

/// Checks platform declarations in `pubspec.yaml`:
/// - only valid platform keys matching `^[a-z][a-z0-9_]*$` are present under
///   `platforms`, `flutter.plugin.platforms`, `flutter.assets[].platforms`,
///   `flutter.shaders[].platforms`, and
///   `flutter.deferred-components[].assets[].platforms`
/// - no platform-specific configuration is present under top-level `platforms`
Iterable<ArchiveIssue> checkPlatforms(String pubspecContent) sync* {
  final map = loadYaml(pubspecContent);
  if (map is! Map) return;

  if (map['platforms'] case final platforms?) {
    if (platforms is Map) {
      for (final key in platforms.keys) {
        if (!_isValidPlatformKey(key)) {
          yield _invalidPlatformKeyIssue('platforms', key);
        }

        final value = platforms[key];
        if (value == null || (value is Map && value.isEmpty)) continue;
        yield ArchiveIssue('Unsupported platform config for `$key`: `$value`.');
      }
    } else {
      yield ArchiveIssue('Unsupported platforms value: `$platforms`.');
    }
  }

  if (map['flutter'] case final Map flutter) {
    if (flutter['plugin'] case final Map plugin) {
      if (plugin['platforms'] case final Map pluginPlatforms) {
        for (final key in pluginPlatforms.keys) {
          if (!_isValidPlatformKey(key)) {
            yield _invalidPlatformKeyIssue('flutter.plugin.platforms', key);
          }
        }
      }
    }

    yield* _checkAssetPlatforms(
      flutter['assets'],
      'flutter.assets[].platforms',
    );
    yield* _checkAssetPlatforms(
      flutter['shaders'],
      'flutter.shaders[].platforms',
    );

    if (flutter['deferred-components'] case final List components) {
      for (final component in components) {
        if (component is Map) {
          yield* _checkAssetPlatforms(
            component['assets'],
            'flutter.deferred-components[].assets[].platforms',
          );
        }
      }
    }
  }
}

Iterable<ArchiveIssue> _checkAssetPlatforms(
  Object? assets,
  String section,
) sync* {
  if (assets is! List) return;
  for (final entry in assets) {
    if (entry is! Map) continue;
    if (entry['platforms'] case final List platforms) {
      for (final key in platforms) {
        if (!_isValidPlatformKey(key)) {
          yield _invalidPlatformKeyIssue(section, key);
        }
      }
    }
  }
}
