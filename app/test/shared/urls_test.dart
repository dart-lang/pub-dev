// Copyright (c) 2018, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:pub_dev/shared/urls.dart';
import 'package:test/test.dart';

void main() {
  group('package page', () {
    test('without host', () {
      expect(pkgPageUrl('foo_bar'), '/packages/foo_bar');
      expect(
        pkgPageUrl('foo_bar', version: '1.0.0'),
        '/packages/foo_bar/versions/1.0.0',
      );
    });

    test('with host', () {
      expect(
        pkgPageUrl('foo_bar', includeHost: true),
        'https://pub.dev/packages/foo_bar',
      );
      expect(
        pkgPageUrl('foo_bar', version: '1.0.0', includeHost: true),
        'https://pub.dev/packages/foo_bar/versions/1.0.0',
      );
    });
  });

  group('documentation page', () {
    test('without host', () {
      expect(pkgDocUrl('foo_bar'), '/documentation/foo_bar/latest/');
      expect(
        pkgDocUrl('foo_bar', version: '1.0.0'),
        '/documentation/foo_bar/1.0.0/',
      );
    });

    test('with host', () {
      expect(
        pkgDocUrl('foo_bar', includeHost: true),
        'https://pub.dev/documentation/foo_bar/latest/',
      );
      expect(
        pkgDocUrl('foo_bar', version: '1.0.0', includeHost: true),
        'https://pub.dev/documentation/foo_bar/1.0.0/',
      );
    });

    test('escaped segments', () {
      expect(
        pkgDocUrl('foo', relativePath: 'árvíztűrő.png'),
        '/documentation/foo/latest/%C3%A1rv%C3%ADzt%C5%B1r%C5%91.png',
      );
    });
  });

  group('SDK urls', () {
    test('dev', () {
      expect(
        dartSdkMainUrl('2.1.0-dev.3.1'),
        'https://api.dart.dev/dev/2.1.0-dev.3.1/',
      );
    });

    test('stable', () {
      expect(dartSdkMainUrl('2.0.0'), 'https://api.dart.dev/stable/2.0.0/');
    });
  });

  group('Infer repository URL', () {
    test('empty or bad input', () {
      expect(inferRepositoryUrl(null), isNull);
      expect(inferRepositoryUrl(''), isNull);
      expect(inferRepositoryUrl('abc 123'), isNull);
      expect(inferRepositoryUrl('ftp://github.com/a/b/c'), isNull);
    });

    test('unknown domain', () {
      expect(inferRepositoryUrl('https://example.com/'), isNull);
      expect(inferRepositoryUrl('https://example.com/a'), isNull);
      expect(inferRepositoryUrl('https://example.com/a/b'), isNull);
    });

    test('github', () {
      final repo = 'https://github.com/user/repo';
      expect(inferRepositoryUrl(repo), repo);
      expect(inferRepositoryUrl('$repo/'), repo);
      expect(inferRepositoryUrl('$repo/a'), repo);
      expect(inferRepositoryUrl('$repo/a/b/c'), repo);
    });

    test('gitlab', () {
      final repo = 'https://gitlab.com/user/repo';
      expect(inferRepositoryUrl(repo), repo);
      expect(inferRepositoryUrl('$repo/'), repo);
      expect(inferRepositoryUrl('$repo/a'), repo);
      expect(inferRepositoryUrl('$repo/a/b/c'), repo);
    });
  });

  group('Infer issue tracker URL', () {
    test('empty or bad input', () {
      expect(inferIssueTrackerUrl(null), isNull);
      expect(inferIssueTrackerUrl(''), isNull);
      expect(inferIssueTrackerUrl('abc 123'), isNull);
      expect(inferIssueTrackerUrl('ftp://github.com/a/b/c'), isNull);
      expect(inferIssueTrackerUrl('package:foo/foo.dart'), isNull);
    });

    test('unknown domain', () {
      expect(inferIssueTrackerUrl('https://example.com/'), isNull);
      expect(inferIssueTrackerUrl('https://example.com/a'), isNull);
      expect(inferIssueTrackerUrl('https://example.com/a/b'), isNull);
    });

    test('github', () {
      final repo = 'https://github.com/user/repo';
      final tracker = '$repo/issues';
      expect(inferIssueTrackerUrl(repo), tracker);
      expect(inferIssueTrackerUrl('$repo/'), tracker);
      expect(inferIssueTrackerUrl('$repo/a'), tracker);
      expect(inferIssueTrackerUrl('$repo/a/b/c'), tracker);
    });

    test('gitlab', () {
      final repo = 'https://gitlab.com/user/repo';
      final tracker = '$repo/issues';
      expect(inferIssueTrackerUrl(repo), tracker);
      expect(inferIssueTrackerUrl('$repo/'), tracker);
      expect(inferIssueTrackerUrl('$repo/a'), tracker);
      expect(inferIssueTrackerUrl('$repo/a/b/c'), tracker);
    });
  });

  group('search urls', () {
    test('non-identifier characters', () {
      expect(searchUrl(q: 'a b'), '/packages?q=a+b');
      expect(searchUrl(q: '<a>'), '/packages?q=%3Ca%3E');
      expect(searchUrl(q: 'ó'), '/packages?q=%C3%B3');
    });

    test('sdk:*', () {
      expect(searchUrl(), '/packages');
      expect(searchUrl(q: 'abc'), '/packages?q=abc');
    });
  });

  group('archive url', () {
    test('without base uri', () {
      expect(
        pkgArchiveDownloadUrl('foo', '1.0.0+1'),
        '/api/archives/foo-1.0.0%2B1.tar.gz',
      );
    });

    test('with base uri', () {
      expect(
        pkgArchiveDownloadUrl(
          'foo',
          '1.0.0+1',
          baseUri: Uri.parse('https://pub.dev/'),
        ),
        'https://pub.dev/api/archives/foo-1.0.0%2B1.tar.gz',
      );
    });
  });

  group('local redirect url', () {
    test('accepted', () {
      final values = [
        '/',
        '/packages/http/versions',
        '/my-packages',
        '/packages?q=sdk:dart',
        '/packages?q=a//b',
        '/packages/foo%20bar',
      ];
      for (final v in values) {
        expect(isValidLocalRedirectUrl(v), true, reason: v);
      }
    });

    test('rejected', () {
      final values = [
        '',
        'https://pub.dev/',
        '//',
        '//example.com',
        '///example.com',
        '/../',
        '/a/../b',
        '/a/%2e%2e/b',
        '/packages#id',
        '/packages/',
        r'/\example.com',
        '/%5Cexample.com',
        '/%5Cexample.com?a=1',
        '/%5Cexample.com/?a=1',
        '/%5cexample.com',
        '/%2Fexample.com',
        '/\t/example.com',
        '/\n/example.com',
        '/\r\n/example.com',
        '/\x00/example.com',
        '/%09/example.com',
        ' /my-packages',
        '/my-packages ',
        '/ /example.com',
        '/%C0%AF/example.com',
      ];
      for (final v in values) {
        expect(isValidLocalRedirectUrl(v), false, reason: v);
      }
    });
  });

  group('GitHub URLs', () {
    test('repository URL', () {
      expect(
        githubRepositoryUrl('dart-lang/pub-dev').toString(),
        'https://github.com/dart-lang/pub-dev',
      );
    });

    test('commit URL', () {
      expect(
        githubCommitUrl(
          repository: 'dart-lang/pub-dev',
          commit: 'a1b2c3d4e5f6',
        ).toString(),
        'https://github.com/dart-lang/pub-dev/commit/a1b2c3d4e5f6',
      );
    });

    test('workflow run URL', () {
      expect(
        githubWorkflowRunUrl(
          repository: 'dart-lang/pub-dev',
          runId: '123456789',
        ).toString(),
        'https://github.com/dart-lang/pub-dev/actions/runs/123456789',
      );
    });

    test('ref URL', () {
      expect(
        githubRefUrl(
          repository: 'dart-lang/pub-dev',
          ref: 'refs/tags/v1.0.0',
        ).toString(),
        'https://github.com/dart-lang/pub-dev/releases/tag/v1.0.0',
      );
      expect(
        githubRefUrl(
          repository: 'dart-lang/pub-dev',
          ref: 'v1.0.0',
          refType: 'tag',
        ).toString(),
        'https://github.com/dart-lang/pub-dev/releases/tag/v1.0.0',
      );
      expect(
        githubRefUrl(
          repository: 'dart-lang/pub-dev',
          ref: 'refs/heads/main',
        ).toString(),
        'https://github.com/dart-lang/pub-dev/tree/main',
      );
      expect(
        githubRefUrl(
          repository: 'dart-lang/pub-dev',
          ref: 'refs/heads/feature/release',
        ).toString(),
        'https://github.com/dart-lang/pub-dev/tree/feature/release',
      );
      expect(
        githubRefUrl(
          repository: 'dart-lang/pub-dev',
          ref: 'custom-branch',
          refType: 'branch',
        ).toString(),
        'https://github.com/dart-lang/pub-dev/tree/custom-branch',
      );
    });

    test('user URL', () {
      expect(githubUserUrl('octocat').toString(), 'https://github.com/octocat');
      expect(githubUserUrl('github-actions[bot]'), isNull);
      expect(githubUserUrl('dependabot[bot]'), isNull);
      expect(githubUserUrl('-invalid'), isNull);
      expect(githubUserUrl('invalid-'), isNull);
      expect(githubUserUrl('in--valid'), isNull);
      expect(githubUserUrl(''), isNull);
    });
  });
}
