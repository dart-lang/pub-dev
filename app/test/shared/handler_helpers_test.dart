// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:io';

import 'package:logging/logging.dart';
import 'package:pub_dev/shared/handler_helpers.dart';
import 'package:shelf/shelf.dart' as shelf;
import 'package:test/test.dart';

void main() {
  group('redirectLoopDetectorWrapper', () {
    Future<List<LogRecord>> runRedirect(
      String requestUrl,
      String? location, {
      int statusCode = 303,
    }) async {
      final logger = Logger.detached('test');
      final records = <LogRecord>[];
      final sub = logger.onRecord.listen(records.add);
      try {
        final handler = redirectLoopDetectorWrapper(
          logger,
          (_) => shelf.Response(
            statusCode,
            headers: {
              if (location != null) HttpHeaders.locationHeader: location,
            },
          ),
        );
        final rs = await handler(shelf.Request('GET', Uri.parse(requestUrl)));
        expect(rs.statusCode, statusCode);
        return records;
      } finally {
        await sub.cancel();
      }
    }

    group('allows non-loop redirects', () {
      final cases = <(String, String)>[
        (
          'https://pub.dev/publishers/flutter.dev/packages?q=publisher%3Aflutter.dev&page=2',
          '/packages?q=publisher%3Aflutter.dev&page=2',
        ),
        ('https://pub.dev/a/b', '/b'),
        ('https://pub.dev/a/b', '../b'),
        ('https://pub.dev/a/b?x=1', '/a/b'),
        ('https://pub.dev/a/b', '/a/b/'),
        ('https://pub.dev/a/b', '//other.dev/a/b'),
        ('http://pub.dev/a/b', 'https://pub.dev/a/b'),
        ('https://pub.dev/a/b', 'https://other.dev/a/b'),
      ];

      for (final (requestUrl, location) in cases) {
        test('$requestUrl -> $location', () async {
          final records = await runRedirect(requestUrl, location);
          expect(records, isEmpty);
        });
      }

      test('304 Not Modified without location header', () async {
        final records = await runRedirect(
          'https://pub.dev/a/b',
          null,
          statusCode: 304,
        );
        expect(records, isEmpty);
      });
    });

    group('detects redirect loops', () {
      final cases = <(String, String)>[
        ('https://pub.dev/a/b', 'https://pub.dev/a/b'),
        ('https://pub.dev/a/b', 'https://pub.dev:443/a/b'),
        ('https://pub.dev/a/b', 'https://PUB.DEV/a/b'),
        ('https://pub.dev/', 'https://pub.dev'),
        ('https://pub.dev/', '/'),
        ('https://pub.dev/', '//pub.dev'),
        (
          'https://pub.dev/packages?q=publisher%3Aflutter.dev&page=2',
          '/packages?q=publisher%3Aflutter.dev&page=2',
        ),
        ('https://pub.dev/a/b', '/a/b'),
        ('https://pub.dev/a/b', './b'),
        ('https://pub.dev/a/b', 'b'),
        ('https://pub.dev/a/b', '//pub.dev/a/b'),
        ('https://pub.dev/a/b', 'https://pub.dev/a/../a/b'),
        ('https://pub.dev/a/b', '/a/b#section'),
        ('https://pub.dev/a/b', '#section'),
        ('https://pub.dev/a/b?x=1', ''),
        ('https://pub.dev/a/b?x=1', '?x=1'),
      ];

      for (final (requestUrl, location) in cases) {
        test('$requestUrl -> $location', () async {
          final records = await runRedirect(requestUrl, location);
          expect(records, hasLength(1));
          expect(records.single.level, Level.SHOUT);
          expect(records.single.message, 'Redirect loop detected.');
        });
      }
    });

    test('throws on missing location header', () async {
      await expectLater(
        () => runRedirect('https://pub.dev/a/b', null),
        throwsArgumentError,
      );
    });

    test('throws on invalid location header', () async {
      await expectLater(
        () => runRedirect('https://pub.dev/a/b', 'http://[::1'),
        throwsFormatException,
      );
    });
  });

  group('sanitizeRequestWrapper', () {
    Future<Uri> runSanitize(String requestUrl) async {
      late Uri seenUri;
      final handler = sanitizeRequestWrapper((request) {
        seenUri = request.requestedUri;
        return shelf.Response.ok('ok');
      });
      final rs = await handler(shelf.Request('GET', Uri.parse(requestUrl)));
      expect(rs.statusCode, 200);
      return seenUri;
    }

    final cases = <(String, String)>[
      ('https://pub.dev/packages/http', 'https://pub.dev/packages/http'),
      ('https://pub.dev//api/packages/foo', 'https://pub.dev/api/packages/foo'),
      ('https://pub.dev/%2Fexample.com/', 'https://pub.dev/example.com/'),
      ('https://pub.dev/%5Cexample.com/', 'https://pub.dev/example.com/'),
      ('https://pub.dev/%5C%5Cexample.com/', 'https://pub.dev/example.com/'),
      ('https://pub.dev/%5C', 'https://pub.dev/'),
      ('https://pub.dev/packages/http%5C', 'https://pub.dev/packages/http/'),
      ('https://pub.dev/a/../b/', 'https://pub.dev/b/'),
      ('https://pub.dev/a%20b/', 'https://pub.dev/a%20b/'),
    ];

    for (final (input, expected) in cases) {
      test('$input -> $expected', () async {
        final seen = await runSanitize(input);
        expect(seen.toString(), expected);
      });
    }
  });
}
