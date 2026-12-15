// Copyright (c) 2020, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async' show FutureOr;
import 'dart:convert' show json, utf8;
import 'dart:io' show gzip;
import 'package:_pub_shared/data/task_payload.dart';
import 'package:clock/clock.dart';
import 'package:http/http.dart' as http;
import 'package:logging/logging.dart';
import 'package:pub_worker/src/analyze.dart' show analyze;
import 'package:pub_worker/src/testing/server.dart';
import 'package:shelf/shelf.dart' as shelf;
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:test/test.dart';

void main() {
  Logger.root.level = Level.ALL;
  Logger.root.onRecord.listen((rec) {
    final time = clock.now();
    for (final line in rec.message.split('\n')) {
      print('$time [${rec.loggerName}] ${rec.level.name}: $line');
    }
    if (rec.error != null) {
      for (final line in '${rec.error}, ${rec.stackTrace}'.split('\n')) {
        print('$time [${rec.loggerName}] ${rec.level.name}: ERROR: $line');
      }
    }
  });

  void testWithServer(
    String name,
    FutureOr<void> Function(PubWorkerTestServer server) fn,
  ) {
    test(name, () async {
      final s = PubWorkerTestServer([]);
      try {
        await s.start();
        await fn(s);
      } finally {
        await s.stop();
      }
    }, timeout: Timeout(Duration(minutes: 5)));
  }

  testWithServer('analyze retry 3.0.0, 3.0.1', (server) async {
    // Add packages to the server
    server.packages.add(
      await Package.fromFiles([
        FileEntry.fromJson(
          name: 'pubspec.yaml',
          data: {
            'name': 'retry',
            'version': '3.0.0',
            'dependencies': {'meta': '^1.0.0'},
            'environment': {'sdk': '>=2.12.0-0 <3.0.0'},
          },
        ),
        FileEntry.fromString(
          name: 'lib/retry.dart',
          contents: '''
        void retry(void Function() fn) { for (var i = 0; i < 5; i++) fn();}
      ''',
        ),
      ]),
    );

    server.packages.add(
      await Package.fromFiles([
        FileEntry.fromJson(
          name: 'pubspec.yaml',
          data: {
            'name': 'retry',
            'version': '3.0.1',
            'dependencies': {'meta': '^1.0.0'},
            'environment': {'sdk': '>=2.12.0-0 <3.0.0'},
          },
        ),
        FileEntry.fromString(
          name: 'lib/retry.dart',
          contents: '''
        import 'package:meta/meta.dart';
        @Sealed()
        void retry(void Function() fn) { for (var i = 0; i < 5; i++) fn();}
      ''',
        ),
      ]),
    );

    server.packages.add(
      await Package.fromFiles([
        FileEntry.fromJson(
          name: 'pubspec.yaml',
          data: {
            'name': 'meta',
            'version': '1.0.0',
            'dependencies': {},
            'environment': {'sdk': '>=2.12.0-0 <3.0.0'},
          },
        ),
        FileEntry.fromString(
          name: 'lib/meta.dart',
          contents: '''
        class Sealed {}
      ''',
        ),
      ]),
    );

    // Start the worker
    final workerCompleted = analyze(
      Payload(
        package: 'retry',
        pubHostedUrl: '${server.baseUrl}',
        versions: [
          VersionTokenPair(version: '3.0.0', token: 'secret-token'),
          VersionTokenPair(version: '3.0.1', token: 'secret-token'),
        ],
      ),
    );

    final result = await server.waitForResult('retry', '3.0.0');
    expect(result.index.blobId, isNotEmpty);

    final gzippedLog = await result.index.fetch('log.txt');
    expect(gzippedLog, isNotNull);
    final log = utf8.fuse(gzip).decode(gzippedLog!);
    print(log);
    expect(log, contains('exited 0'));

    final catGzipped = await result.index.fetch('doc/categories.json');
    expect(catGzipped, isNotNull);
    final categories = json.fuse(utf8).fuse(gzip).decode(catGzipped!);
    expect(categories, equals([]));

    expect(await result.index.fetch('summary.json'), isNotNull);

    await server.waitForResult('retry', '3.0.1');

    await workerCompleted;
  });

  testWithServer('analyze uses distinct callbackUrl for task callbacks', (
    server,
  ) async {
    server.packages.add(
      await Package.fromFiles([
        FileEntry.fromJson(
          name: 'pubspec.yaml',
          data: {
            'name': 'retry',
            'version': '3.0.0',
            'environment': {'sdk': '>=2.12.0-0 <3.0.0'},
          },
        ),
        FileEntry.fromString(
          name: 'lib/retry.dart',
          contents:
              'void retry(void Function() fn) { for (var i = 0; i < 5; i++) fn(); }',
        ),
      ]),
    );

    const callbackPrefix = '/_tasks/20261204t120000';
    final callbackPaths = <String>[];
    final proxyClient = http.Client();
    final proxyServer = await shelf_io.serve(
      (shelf.Request req) async {
        final rawPath = '/${req.url.path}';
        // Reject unprefixed /api/tasks/ requests to verify callbacks use callbackUrl.
        if (rawPath.startsWith('/api/tasks/')) {
          return shelf.Response.forbidden(
            'Task callbacks must use callbackUrl',
          );
        }
        final String targetPath;
        if (rawPath.startsWith('$callbackPrefix/api/tasks/')) {
          callbackPaths.add(rawPath);
          targetPath = rawPath.substring(callbackPrefix.length);
        } else {
          targetPath = rawPath;
        }
        final targetUri = server.baseUrl.replace(
          path: targetPath,
          query: req.url.hasQuery ? req.url.query : null,
        );
        final forward = http.Request(req.method, targetUri)
          ..followRedirects = false;
        req.headers.forEach((k, v) {
          if (k.toLowerCase() != 'host') {
            forward.headers[k] = v;
          }
        });
        forward.bodyBytes = await req.read().expand((c) => c).toList();
        final streamed = await proxyClient.send(forward);
        final body = await streamed.stream.toBytes();
        final headers = Map<String, String>.from(streamed.headers)
          ..remove('transfer-encoding');
        return shelf.Response(
          streamed.statusCode,
          body: body,
          headers: headers,
        );
      },
      'localhost',
      0,
    );

    try {
      final proxyBase = 'http://localhost:${proxyServer.port}';
      final workerCompleted = analyze(
        Payload(
          package: 'retry',
          pubHostedUrl: '$proxyBase/',
          callbackUrl: '$proxyBase$callbackPrefix/',
          versions: [VersionTokenPair(version: '3.0.0', token: 'secret-token')],
        ),
      );

      final result = await server.waitForResult('retry', '3.0.0');
      expect(result.index.blobId, isNotEmpty);
      expect(await result.index.fetch('summary.json'), isNotNull);
      await workerCompleted;

      expect(callbackPaths, [
        '$callbackPrefix/api/tasks/retry/3.0.0/upload',
        '$callbackPrefix/api/tasks/retry/3.0.0/finished',
      ]);
    } finally {
      await proxyServer.close(force: true);
      proxyClient.close();
    }
  });
}
