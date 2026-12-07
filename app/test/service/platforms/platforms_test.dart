// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';
import 'dart:io';

import 'package:_pub_shared/data/completion.dart';
import 'package:_pub_shared/search/tags.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:path/path.dart' as p;
import 'package:pub_dev/frontend/static_files.dart';
import 'package:pub_dev/frontend/templates/views/shared/search_banner.dart';
import 'package:pub_dev/search/mem_index.dart';
import 'package:pub_dev/search/search_service.dart';
import 'package:pub_dev/service/platforms/models.dart';
import 'package:test/test.dart';

void main() {
  test('isValidPlatformKey', () {
    expect(isValidPlatformKey('android'), isTrue);
    expect(isValidPlatformKey('tizen'), isTrue);
    expect(isValidPlatformKey('webos'), isTrue);
    expect(isValidPlatformKey('harmony_os'), isTrue);
    expect(isValidPlatformKey('foo-bar2'), isTrue);
    expect(isValidPlatformKey('a'), isTrue);

    expect(isValidPlatformKey(''), isFalse);
    expect(isValidPlatformKey('Android'), isFalse);
    expect(isValidPlatformKey('123'), isFalse);
    expect(isValidPlatformKey('-foo'), isFalse);
    expect(isValidPlatformKey('_foo'), isFalse);
    expect(isValidPlatformKey('foo.bar'), isFalse);
    expect(isValidPlatformKey('foo bar'), isFalse);
  });

  test('validate doc/platforms.yaml', () {
    final file = File(p.join(resolveAppDir(), '../doc/platforms.yaml'));
    expect(file.existsSync(), isTrue);

    // Parse directly from disk so errors fail the test instead of falling back.
    final content = RegisteredPlatformsFileContent.fromYaml(
      file.readAsStringSync(),
    );
    final platforms = content.platforms;

    // Entries must be sorted alphabetically by platform key.
    final orderedKeys = platforms.map((e) => e.platform).toList()..sort();
    expect(
      platforms.map((e) => e.platform).toList(),
      orderedKeys,
      reason: 'Entries in doc/platforms.yaml must be in alphabetical order.',
    );

    // Per RFC 440.0000, featured is reserved for a future design and must be
    // omitted (false) for now.
    for (final entry in platforms) {
      expect(
        entry.featured,
        isFalse,
        reason:
            '"${entry.platform}" must omit `featured` until featured criteria '
            'are defined.',
      );
    }

    // Singleton matches file content.
    expect(
      registeredPlatforms.platforms.map((e) => e.platform).toList(),
      platforms.map((e) => e.platform).toList(),
    );
  });

  group('RegisteredPlatformsFileContent.fromYaml', () {
    test('parses empty platforms list', () {
      final parsed = RegisteredPlatformsFileContent.fromYaml('platforms: []');
      expect(parsed.platforms, isEmpty);
      expect(parsed.allSearchablePlatforms, PlatformTagValue.values.toSet());
    });

    test('parses valid registered platforms', () {
      final parsed = RegisteredPlatformsFileContent.fromYaml('''
platforms:
  - platform: bar_os
    displayName: barOS
    homepage: https://github.com/bar/bar
  - platform: foo-os
    displayName: Foo OS
    homepage: https://example.com/foo
    featured: true
''');
      expect(parsed.platforms, hasLength(2));
      expect(parsed.asMap['bar_os']?.displayName, 'barOS');
      expect(parsed.asMap['bar_os']?.homepage, 'https://github.com/bar/bar');
      expect(parsed.asMap['bar_os']?.featured, isFalse);
      expect(parsed.asMap['foo-os']?.featured, isTrue);
      expect(parsed.allSearchablePlatforms, containsAll(['bar_os', 'foo-os']));
      expect(
        parsed.allSearchablePlatformTags,
        containsAll(['platform:android', 'platform:bar_os', 'platform:foo-os']),
      );
    });

    final throwsWrappedFormatException = throwsA(
      isA<CheckedFromJsonException>().having(
        (e) => e.innerError,
        'innerError',
        isA<FormatException>(),
      ),
    );

    test('rejects malformed platform key', () {
      expect(
        () => RegisteredPlatformsFileContent.fromYaml('''
platforms:
  - platform: FooOS
    displayName: Foo OS
    homepage: https://example.com/foo
'''),
        throwsWrappedFormatException,
      );
    });

    test('rejects collision with built-in platform', () {
      for (final builtIn in PlatformTagValue.values) {
        expect(
          () => RegisteredPlatformsFileContent.fromYaml('''
platforms:
  - platform: $builtIn
    displayName: Built-in
    homepage: https://example.com/$builtIn
'''),
          throwsWrappedFormatException,
          reason: builtIn,
        );
      }
    });

    test('rejects duplicate platform keys', () {
      expect(
        () => RegisteredPlatformsFileContent.fromYaml('''
platforms:
  - platform: foo
    displayName: Foo OS
    homepage: https://example.com/foo
  - platform: foo
    displayName: Foo OS 2
    homepage: https://example.com/foo2
'''),
        throwsWrappedFormatException,
      );
    });

    test('rejects empty displayName', () {
      expect(
        () => RegisteredPlatformsFileContent.fromYaml('''
platforms:
  - platform: foo
    displayName: "   "
    homepage: https://example.com/foo
'''),
        throwsWrappedFormatException,
      );
    });

    test('rejects invalid or non-https homepage', () {
      for (final badUrl in [
        'http://example.com/foo',
        'ftp://example.com/foo',
        'https://',
        'not-a-url',
      ]) {
        expect(
          () => RegisteredPlatformsFileContent.fromYaml('''
platforms:
  - platform: foo
    displayName: Foo OS
    homepage: "$badUrl"
'''),
          throwsWrappedFormatException,
          reason: badUrl,
        );
      }
    });

    test('rejects unrecognized keys and null platforms list', () {
      expect(
        () => RegisteredPlatformsFileContent.fromYaml('''
platforms:
  - platform: foo
    displayName: Foo OS
    homepage: https://example.com/foo
    unknownKey: true
'''),
        throwsException,
      );
      expect(
        () => RegisteredPlatformsFileContent.fromYaml('platforms:'),
        throwsException,
      );
    });
  });

  group('search indexing and completion for registered platforms', () {
    test('isIndexedTag filters platform tags to built-in and registered', () {
      final registry = RegisteredPlatformsFileContent.fromYaml('''
platforms:
  - platform: tizen
    displayName: Tizen
    homepage: https://example.com/tizen
''');
      expect(registry.isIndexedTag('sdk:flutter'), isTrue);
      expect(registry.isIndexedTag('is:plugin'), isTrue);
      expect(registry.isIndexedTag('platform:android'), isTrue);
      expect(registry.isIndexedTag('platform:tizen'), isTrue);
      expect(registry.isIndexedTag('platform:unregistered'), isFalse);
      expect(registry.isIndexedTag('platform:'), isFalse);
    });

    test(
      'InMemoryPackageIndex matches registered platform:<key> queries',
      () async {
        final registry = RegisteredPlatformsFileContent.fromYaml('''
platforms:
  - platform: tizen
    displayName: Tizen
    homepage: https://example.com/tizen
''');
        final tizenTags = [
          'sdk:flutter',
          'platform:tizen',
          'platform:unregistered',
        ].where(registry.isIndexedTag).toList();
        final androidTags = [
          'sdk:flutter',
          'platform:android',
        ].where(registry.isIndexedTag).toList();

        final index = InMemoryPackageIndex(
          documents: [
            PackageDocument(
              package: 'url_launcher_tizen',
              version: '1.0.0',
              tags: tizenTags,
            ),
            PackageDocument(
              package: 'url_launcher_android',
              version: '1.0.0',
              tags: androidTags,
            ),
          ],
        );

        final tizenResult = await index.search(
          ServiceSearchQuery.parse(query: 'platform:tizen'),
        );
        expect(tizenResult.packageHits.map((h) => h.package), [
          'url_launcher_tizen',
        ]);

        final negatedResult = await index.search(
          ServiceSearchQuery.parse(query: '-platform:tizen'),
        );
        expect(negatedResult.packageHits.map((h) => h.package), [
          'url_launcher_android',
        ]);

        final unregisteredResult = await index.search(
          ServiceSearchQuery.parse(query: 'platform:unregistered'),
        );
        expect(unregisteredResult.packageHits, isEmpty);
      },
    );

    test('completionDataJson includes registered platforms', () {
      final data = CompletionData.fromJson(
        json.decode(
              completionDataJson(
                platforms: [...PlatformTagValue.values, 'tizen'],
              ),
            )
            as Map<String, Object?>,
      );
      final platformRule = data.completions.firstWhere(
        (r) => r.match.contains('platform:'),
      );
      expect(platformRule.options, containsAll(['android', 'tizen']));
    });
  });
}
