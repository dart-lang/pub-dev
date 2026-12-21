// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';
import 'dart:io';

import 'package:_pub_shared/data/completion.dart';
import 'package:_pub_shared/search/search_form.dart';
import 'package:_pub_shared/search/tags.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:path/path.dart' as p;
import 'package:pub_dev/fake/backend/fake_pub_worker.dart';
import 'package:pub_dev/frontend/dom/dom.dart' as d;
import 'package:pub_dev/frontend/static_files.dart';
import 'package:pub_dev/frontend/templates/views/pkg/index.dart';
import 'package:pub_dev/frontend/templates/views/shared/search_banner.dart';
import 'package:pub_dev/scorecard/backend.dart';
import 'package:pub_dev/search/mem_index.dart';
import 'package:pub_dev/search/search_client.dart';
import 'package:pub_dev/search/search_service.dart';
import 'package:pub_dev/search/updater.dart';
import 'package:pub_dev/service/platforms/models.dart';
import 'package:pub_dev/service/topics/count_topics.dart';
import 'package:test/test.dart';

import '../../frontend/handlers/_utils.dart';
import '../../package/backend_test_utils.dart';
import '../../shared/handlers_test_utils.dart';
import '../../shared/test_models.dart';
import '../../shared/test_services.dart';

void main() {
  test('isValidPlatformKey', () {
    expect(isValidPlatformKey('android'), isTrue);
    expect(isValidPlatformKey('tizen'), isTrue);
    expect(isValidPlatformKey('webos'), isTrue);
    expect(isValidPlatformKey('harmony_os'), isTrue);
    expect(isValidPlatformKey('foo_bar2'), isTrue);
    expect(isValidPlatformKey('a'), isTrue);

    expect(isValidPlatformKey(''), isFalse);
    expect(isValidPlatformKey('Android'), isFalse);
    expect(isValidPlatformKey('123'), isFalse);
    expect(isValidPlatformKey('-foo'), isFalse);
    expect(isValidPlatformKey('_foo'), isFalse);
    expect(isValidPlatformKey('foo-bar'), isFalse);
    expect(isValidPlatformKey('foo-bar2'), isFalse);
    expect(isValidPlatformKey('foo.bar'), isFalse);
    expect(isValidPlatformKey('foo bar'), isFalse);
  });

  test('validate doc/platforms.yaml', () {
    final file = File(p.join(resolveAppDir(), '../doc/platforms.yaml'));
    expect(file.existsSync(), isTrue);

    final content = RegisteredPlatformsFileContent.fromYaml(
      file.readAsStringSync(),
    );
    final platforms = content.platforms;
    expect(platforms, isNotEmpty);
    expect(content.featuredPlatforms, isNotEmpty);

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
      expect(parsed.featuredPlatforms, isEmpty);
      expect(parsed.allPlatformKeys, isEmpty);
    });

    test('parses valid registered platforms', () {
      final parsed = RegisteredPlatformsFileContent.fromYaml('''
platforms:
  - platform: bar_os
    displayName: barOS
    homepage: https://github.com/bar/bar
  - platform: foo_os2
    displayName: Foo OS
    homepage: https://example.com/foo
    featured: true
''');
      expect(parsed.platforms, hasLength(2));
      expect(parsed.asMap['bar_os']?.displayName, 'barOS');
      expect(parsed.asMap['bar_os']?.homepage, 'https://github.com/bar/bar');
      expect(parsed.asMap['bar_os']?.featured, isFalse);
      expect(parsed.asMap['foo_os2']?.featured, isTrue);
      expect(parsed.featuredPlatforms.map((e) => e.platform), ['foo_os2']);
      expect(parsed.allPlatformKeys, {'bar_os', 'foo_os2'});
      expect(parsed.allPlatformTags, {'platform:bar_os', 'platform:foo_os2'});
    });

    final throwsWrappedFormatException = throwsA(
      isA<CheckedFromJsonException>().having(
        (e) => e.innerError,
        'innerError',
        isA<FormatException>(),
      ),
    );

    test('rejects malformed platform key', () {
      for (final badKey in ['FooOS', 'foo-os']) {
        expect(
          () => RegisteredPlatformsFileContent.fromYaml('''
platforms:
  - platform: $badKey
    displayName: Foo OS
    homepage: https://example.com/foo
'''),
          throwsA(
            isA<CheckedFromJsonException>().having(
              (e) => e.innerError,
              'innerError',
              isA<FormatException>().having(
                (e) => e.message,
                'message',
                '"$badKey" must match ^[a-z][a-z0-9_]*\$.',
              ),
            ),
          ),
          reason: badKey,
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

  group('search indexing, completion, and sidebar filters', () {
    test('isIndexedTag filters platform tags to registered platforms', () {
      final registry = RegisteredPlatformsFileContent.fromYaml('''
platforms:
  - platform: android
    displayName: Android
    homepage: https://www.android.com/
    featured: true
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
  - platform: android
    displayName: Android
    homepage: https://www.android.com/
    featured: true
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

    test('completionDataJson includes provided platforms', () {
      final data = CompletionData.fromJson(
        json.decode(completionDataJson(platforms: ['android', 'tizen']))
            as Map<String, Object?>,
      );
      final platformRule = data.completions.firstWhere(
        (r) => r.match.contains('platform:'),
      );
      expect(platformRule.options, ['android', 'tizen']);
    });

    test('packageListingNode renders only featured platforms in sidebar', () {
      final registry = RegisteredPlatformsFileContent.fromYaml('''
platforms:
  - platform: steamos
    displayName: SteamOS
    homepage: https://example.com/steamos
    featured: true
  - platform: android
    displayName: Android
    homepage: https://www.android.com/
    featured: true
  - platform: tizen
    displayName: Tizen
    homepage: https://example.com/tizen
''');
      final html = packageListingNode(
        searchForm: SearchForm(),
        listingInfo: d.fragment([]),
        packageList: d.fragment([]),
        pagination: null,
        openSections: null,
        featuredPlatforms: registry.featuredPlatforms,
      ).toString();

      expect(html, contains('data-tag="platform:android"'));
      expect(html, contains('data-action="filter-platform-steamos"'));
      expect(html, contains('data-tag="platform:steamos"'));
      expect(
        html.indexOf('data-tag="platform:steamos"'),
        lessThan(html.indexOf('data-tag="platform:android"')),
      );
      expect(
        html,
        contains(
          'title="Show only packages that support the SteamOS platform."',
        ),
      );
      expect(html, isNot(contains('platform:tizen')));
    });

    test(
      'packageListingNode defaults to featured platforms from doc/platforms.yaml',
      () {
        final html = packageListingNode(
          searchForm: SearchForm(),
          listingInfo: d.fragment([]),
          packageList: d.fragment([]),
          pagination: null,
          openSections: null,
        ).toString();

        for (final entry in registeredPlatforms.featuredPlatforms) {
          expect(html, contains('data-tag="platform:${entry.platform}"'));
          expect(html, contains('>${entry.displayName}<'));
        }
      },
    );

    testWithProfile(
      'upload, fake analysis, and search index update with custom platforms',
      fn: () async {
        final registry = RegisteredPlatformsFileContent(
          platforms: [
            ...registeredPlatforms.platforms,
            RegisteredPlatform(
              platform: 'tizen',
              displayName: 'Tizen',
              homepage: 'https://example.com/tizen',
            ),
          ],
        );

        await withRegisteredPlatforms(registry, () async {
          final client = createPubApiClient(authToken: userClientToken);

          // Valid top-level `platforms:` declaring registered and unregistered keys.
          final pkgPubspec =
              '${generatePubspecYaml('custom_platform_pkg', '1.0.0')}\n'
              'platforms:\n'
              '  tizen:\n'
              '  unregistered_os:\n';
          final pkgUpload = await client.uploadPackageBytes(
            await packageArchiveBytes(pubspecContent: pkgPubspec),
          );
          expect(pkgUpload.success.message, contains('Successfully uploaded'));

          // Valid `flutter.plugin.platforms:` and asset filters declaring custom keys.
          final pluginPubspec = '''
name: custom_plugin_pkg
version: 1.0.0
description: Flutter plugin targeting custom out-of-tree platforms.
homepage: https://github.com/example/custom_plugin_pkg
environment:
  sdk: '^3.0.0'
  flutter: '>=3.0.0'
flutter:
  plugin:
    platforms:
      tizen:
        pluginClass: TizenPlugin
      unregistered_os:
        pluginClass: OtherPlugin
  assets:
    - path: assets/icons/
      platforms:
        - android
        - tizen
  shaders:
    - path: shaders/blur.frag
      platforms:
        - tizen
  deferred-components:
    - name: gallery_module
      assets:
        - path: assets/gallery/
          platforms:
            - unregistered_os
''';
          final pluginUpload = await client.uploadPackageBytes(
            await packageArchiveBytes(pubspecContent: pluginPubspec),
          );
          expect(
            pluginUpload.success.message,
            contains('Successfully uploaded'),
          );

          // Malformed platform keys are rejected at upload time across all sections.
          final badUploads = <(String, String, String)>[
            (
              'platforms',
              'InvalidPlatform',
              '${generatePubspecYaml('bad_platform_pkg', '1.0.0')}\n'
                  'platforms:\n'
                  '  InvalidPlatform:\n',
            ),
            (
              'platforms',
              'foo-bar',
              '${generatePubspecYaml('bad_hyphen_pkg', '1.0.0')}\n'
                  'platforms:\n'
                  '  foo-bar:\n',
            ),
            (
              'flutter.plugin.platforms',
              'foo-bar',
              '''
name: bad_plugin_pkg
version: 1.0.0
description: Flutter plugin with a malformed platform key.
homepage: https://github.com/example/bad_plugin_pkg
environment:
  sdk: '^3.0.0'
  flutter: '>=3.0.0'
flutter:
  plugin:
    platforms:
      foo-bar:
        pluginClass: FooPlugin
''',
            ),
            (
              'flutter.assets[].platforms',
              'foo-bar',
              '${generatePubspecYaml('bad_asset_pkg', '1.0.0')}\n'
                  'flutter:\n'
                  '  assets:\n'
                  '    - path: assets/icons/\n'
                  '      platforms:\n'
                  '        - foo-bar\n',
            ),
            (
              'flutter.shaders[].platforms',
              'SteamOS',
              '${generatePubspecYaml('bad_shader_pkg', '1.0.0')}\n'
                  'flutter:\n'
                  '  shaders:\n'
                  '    - path: shaders/blur.frag\n'
                  '      platforms:\n'
                  '        - SteamOS\n',
            ),
            (
              'flutter.deferred-components[].assets[].platforms',
              'foo-bar',
              '${generatePubspecYaml('bad_deferred_pkg', '1.0.0')}\n'
                  'flutter:\n'
                  '  deferred-components:\n'
                  '    - name: gallery_module\n'
                  '      assets:\n'
                  '        - path: assets/gallery/\n'
                  '          platforms:\n'
                  '            - foo-bar\n',
            ),
          ];
          for (final (section, key, pubspec) in badUploads) {
            await expectApiException(
              client.uploadPackageBytes(
                await packageArchiveBytes(pubspecContent: pubspec),
              ),
              status: 400,
              code: 'PackageRejected',
              message:
                  'Unsupported platform key in `$section`: `$key`. '
                  r'Platform keys must match `^[a-z][a-z0-9_]*$`.',
            );
          }

          await processTasksWithFakePanaAndDartdoc();
          await indexUpdater.updateAllPackages();

          // Raw derived tags keep both registered and unregistered platforms.
          for (final pkg in ['custom_platform_pkg', 'custom_plugin_pkg']) {
            final score = await scoreCardBackend.getVersionScore(pkg);
            expect(
              score.tags,
              containsAll(['platform:tizen', 'platform:unregistered_os']),
              reason: pkg,
            );
          }

          // Registered custom platform is searchable (positive and negated).
          final tizenHits = await searchClient.search(
            ServiceSearchQuery.parse(query: 'platform:tizen'),
            skipCache: true,
          );
          expect(
            tizenHits.packageHits.map((h) => h.package),
            unorderedEquals(['custom_platform_pkg', 'custom_plugin_pkg']),
          );

          final excludedHits = await searchClient.search(
            ServiceSearchQuery.parse(query: '-platform:tizen'),
            skipCache: true,
          );
          final excludedPackages = excludedHits.packageHits
              .map((h) => h.package)
              .toList();
          expect(excludedPackages, contains('oxygen'));
          expect(
            excludedPackages,
            isNot(
              anyElement(isIn(['custom_platform_pkg', 'custom_plugin_pkg'])),
            ),
          );

          // Unregistered custom platform is filtered out of the search index.
          final unregisteredHits = await searchClient.search(
            ServiceSearchQuery.parse(query: 'platform:unregistered_os'),
            skipCache: true,
          );
          expect(unregisteredHits.packageHits, isEmpty);

          // Search input completion lists registered custom platforms only.
          await countTopics();
          final completionRs = await issueGet(
            '/api/search-input-completion-data',
            headers: {'accept': 'application/json'},
          );
          expect(completionRs.statusCode, 200);
          final completion = CompletionData.fromJson(
            json.decode(await completionRs.readAsString())
                as Map<String, Object?>,
          );
          final platformRule = completion.completions.firstWhere(
            (r) => r.match.contains('platform:'),
          );
          expect(platformRule.options, contains('tizen'));
          expect(platformRule.options, isNot(contains('unregistered_os')));
        });
      },
    );
  });
}
