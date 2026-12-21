// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pub_dev/package/github_repository_verifier.dart';
import 'package:test/test.dart';

void main() {
  group('GitHubRepositoryVerifier', () {
    Future<bool> mayExist(int statusCode) => GitHubRepositoryVerifier(
      client: MockClient((rq) async {
        expect(rq.method, 'HEAD');
        expect(rq.url.toString(), 'https://github.com/dart-lang/pub-dev');
        return http.Response('', statusCode);
      }),
    ).mayExist('dart-lang/pub-dev');

    test('existing repository', () async {
      expect(await mayExist(200), isTrue);
    });

    test('non-existing repository', () async {
      expect(await mayExist(404), isFalse);
    });

    test('inconclusive responses do not block', () async {
      for (final code in [403, 429, 500, 503]) {
        expect(await mayExist(code), isTrue, reason: '$code');
      }
    });

    test('network issue does not block', () async {
      final verifier = GitHubRepositoryVerifier(
        client: MockClient((_) async => throw http.ClientException('failed')),
      );
      expect(await verifier.mayExist('dart-lang/pub-dev'), isTrue);
    });
  });
}
