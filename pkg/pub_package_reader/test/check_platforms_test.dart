// Copyright (c) 2021, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';

import 'package:pub_package_reader/src/check_platforms.dart';
import 'package:test/test.dart';

void main() {
  group('platforms', _platforms);
  group('flutter platforms', _flutterPlatforms);
  _basePlatformTests('android');
  _basePlatformTests('ios');
  _basePlatformTests('linux');
  _basePlatformTests('macos');
  _basePlatformTests('web');
  _basePlatformTests('windows');
}

List<String> _check(Map content) {
  return checkPlatforms(
    json.encode({
      'name': 'example',
      'environment': {'sdk': '>=2.14.0 <3.0.0'},
      ...content,
    }),
  ).map((e) => e.message).toList();
}

String _invalidKeyMessage(String section, Object? key) =>
    'Unsupported platform key in `$section`: `$key`. '
    r'Platform keys must match `^[a-z][a-z0-9_]*$`.';

void _platforms() {
  test('no key present', () {
    expect(_check({}), isEmpty);
  });

  test('key present with null content', () {
    expect(_check({'platforms': null}), isEmpty);
  });

  test('key present with empty content', () {
    expect(_check({'platforms': {}}), isEmpty);
  });

  test('unexpected platforms value', () {
    expect(_check({'platforms': []}), ['Unsupported platforms value: `[]`.']);
  });

  test('valid out-of-tree platform keys', () {
    expect(
      _check({
        'platforms': {
          'c64': null,
          'tizen': null,
          'webos': {},
          'harmony_os': null,
          'foo_2': null,
        },
      }),
      isEmpty,
    );
  });

  test('invalid out-of-tree platform config value', () {
    expect(
      _check({
        'platforms': {'tizen': true},
      }),
      ['Unsupported platform config for `tizen`: `true`.'],
    );
  });

  test('malformed platform keys', () {
    for (final key in [
      'Android',
      '123',
      '-foo',
      '_foo',
      'foo-2',
      'foo-bar',
      'foo.bar',
      'foo\n',
      '',
    ]) {
      expect(
        _check({
          'platforms': {key: null},
        }),
        [_invalidKeyMessage('platforms', key)],
        reason: key,
      );
    }
    expect(
      checkPlatforms(
        'name: example\n'
        'environment:\n'
        '  sdk: ">=2.14.0 <3.0.0"\n'
        'platforms:\n'
        '  123:\n',
      ).map((e) => e.message).toList(),
      [_invalidKeyMessage('platforms', 123)],
    );
  });
}

void _flutterPlatforms() {
  test('valid flutter.plugin.platforms keys and arbitrary values', () {
    expect(
      _check({
        'flutter': {
          'plugin': {
            'platforms': {
              'android': {'pluginClass': 'MyPlugin'},
              'tizen': {'pluginClass': 'TizenPlugin', 'tizenCustom': 'value'},
              'steamos': {'steamosFoo': 'hello'},
              'harmony_os2': null,
              'webos': {},
              // Platform map values are validated by the flutter tool, not here.
              'custom_os': 'not-a-map',
            },
          },
        },
      }),
      isEmpty,
    );
  });

  test('malformed flutter.plugin.platforms keys', () {
    for (final key in [
      'Android',
      'pluginClass',
      'foo-bar',
      '123',
      '-foo',
      '_foo',
      'foo.bar',
      '',
    ]) {
      expect(
        _check({
          'flutter': {
            'plugin': {
              'platforms': {
                key: {'pluginClass': 'MyPlugin'},
              },
            },
          },
        }),
        [_invalidKeyMessage('flutter.plugin.platforms', key)],
        reason: key,
      );
    }
    expect(
      checkPlatforms(
        'name: example\n'
        'flutter:\n'
        '  plugin:\n'
        '    platforms:\n'
        '      123:\n'
        '        pluginClass: MyPlugin\n',
      ).map((e) => e.message).toList(),
      [_invalidKeyMessage('flutter.plugin.platforms', 123)],
    );
  });

  test('valid asset, shader, and deferred-component platform filters', () {
    expect(
      _check({
        'flutter': {
          'assets': [
            'assets/plain.png',
            {'path': 'assets/unfiltered/'},
            {'path': 'assets/null_platforms/', 'platforms': null},
            {'path': 'assets/empty_platforms/', 'platforms': []},
            {
              'path': 'assets/icons/',
              'platforms': ['android', 'steamos', 'harmony_os2'],
            },
          ],
          'shaders': [
            'shaders/plain.frag',
            {
              'path': 'shaders/blur.frag',
              'platforms': ['ios', 'tizen'],
            },
          ],
          'deferred-components': [
            {'name': 'no_assets'},
            {
              'name': 'gallery_module',
              'assets': [
                'assets/gallery/plain.png',
                {
                  'path': 'assets/gallery/',
                  'platforms': ['linux', 'webos'],
                },
              ],
            },
          ],
        },
      }),
      isEmpty,
    );
  });

  test('malformed flutter.assets[].platforms entries', () {
    for (final Object? key in ['Android', 'foo-bar', '', 123, null, true]) {
      expect(
        _check({
          'flutter': {
            'assets': [
              {
                'path': 'assets/icons/',
                'platforms': ['android', key],
              },
            ],
          },
        }),
        [_invalidKeyMessage('flutter.assets[].platforms', key)],
        reason: '$key',
      );
    }
  });

  test('malformed flutter.shaders[].platforms entries', () {
    expect(
      _check({
        'flutter': {
          'shaders': [
            {
              'path': 'shaders/blur.frag',
              'platforms': ['SteamOS', 'foo-bar', 123],
            },
          ],
        },
      }),
      [
        _invalidKeyMessage('flutter.shaders[].platforms', 'SteamOS'),
        _invalidKeyMessage('flutter.shaders[].platforms', 'foo-bar'),
        _invalidKeyMessage('flutter.shaders[].platforms', 123),
      ],
    );
  });

  test(
    'malformed flutter.deferred-components[].assets[].platforms entries',
    () {
      expect(
        _check({
          'flutter': {
            'deferred-components': [
              {
                'name': 'first',
                'assets': [
                  {
                    'path': 'assets/a/',
                    'platforms': ['foo-bar'],
                  },
                ],
              },
              {
                'name': 'second',
                'assets': [
                  {
                    'path': 'assets/b/',
                    'platforms': ['android', null],
                  },
                ],
              },
            ],
          },
        }),
        [
          _invalidKeyMessage(
            'flutter.deferred-components[].assets[].platforms',
            'foo-bar',
          ),
          _invalidKeyMessage(
            'flutter.deferred-components[].assets[].platforms',
            null,
          ),
        ],
      );
    },
  );

  test(
    'checks flutter sections even when top-level platforms is null or invalid',
    () {
      expect(
        _check({
          'platforms': null,
          'flutter': {
            'plugin': {
              'platforms': {'foo-bar': {}},
            },
          },
        }),
        [_invalidKeyMessage('flutter.plugin.platforms', 'foo-bar')],
      );
      expect(
        _check({
          'platforms': [],
          'flutter': {
            'plugin': {
              'platforms': {'foo-bar': {}},
            },
            'assets': [
              {
                'path': 'assets/a/',
                'platforms': ['Bad'],
              },
            ],
          },
        }),
        [
          'Unsupported platforms value: `[]`.',
          _invalidKeyMessage('flutter.plugin.platforms', 'foo-bar'),
          _invalidKeyMessage('flutter.assets[].platforms', 'Bad'),
        ],
      );
    },
  );

  test('ignores unexpected container shapes under flutter', () {
    expect(_check({'flutter': null}), isEmpty);
    expect(_check({'flutter': 'invalid'}), isEmpty);
    expect(
      _check({
        'flutter': {
          'plugin': 'invalid',
          'assets': 'invalid',
          'shaders': {
            'platforms': ['Bad'],
          },
          'deferred-components': 'invalid',
        },
      }),
      isEmpty,
    );
    expect(
      _check({
        'flutter': {
          'plugin': {
            'platforms': ['Android'],
          },
          'assets': [
            null,
            {'path': 'assets/a/', 'platforms': 'Android'},
          ],
          'deferred-components': [
            'invalid',
            {'name': 'm', 'assets': 'invalid'},
          ],
        },
      }),
      isEmpty,
    );
    expect(
      _check({
        'flutter': {
          'plugin': {'platforms': null},
        },
      }),
      isEmpty,
    );
  });
}

void _basePlatformTests(String platform) {
  group('base $platform config', () {
    test('key present with null content', () {
      expect(
        _check({
          'platforms': {platform: null},
        }),
        isEmpty,
      );
    });

    test('key present with empty content', () {
      expect(
        _check({
          'platforms': {platform: {}},
        }),
        isEmpty,
      );
    });

    test('key present with `true`', () {
      expect(
        _check({
          'platforms': {platform: true},
        }),
        ['Unsupported platform config for `$platform`: `true`.'],
      );
    });

    test('key present with `false`', () {
      expect(
        _check({
          'platforms': {platform: false},
        }),
        ['Unsupported platform config for `$platform`: `false`.'],
      );
    });

    test('key present with unexpected content', () {
      expect(
        _check({
          'platforms': {
            platform: {'unexpected': 'value'},
          },
        }),
        ['Unsupported platform config for `$platform`: `{unexpected: value}`.'],
      );
    });
  });
}
