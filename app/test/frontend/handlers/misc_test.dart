// Copyright (c) 2025, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:pub_dev/shared/configuration.dart';
import 'package:pub_dev/shared/redis_cache.dart';
import 'package:pub_dev/tool/test_profile/models.dart';
import 'package:test/test.dart';

import '../../shared/test_services.dart';
import '_utils.dart';

void main() {
  group('404 page', () {
    testWithProfile(
      'without additional action',
      fn: () async {
        final rs = await issueGet('/subdir/not-existing-package');
        await expectHtmlResponse(
          rs,
          status: 404,
          present: ['404 Not Found'],
          absent: [
            '/packages/not-existing-package', // link to package page
            '/packages?q=not-existing-package', // link to search page
          ],
        );
      },
    );

    testWithProfile(
      'link to package page',
      fn: () async {
        final rs = await issueGet('/oxygen');
        await expectHtmlResponse(
          rs,
          status: 404,
          present: [
            '404 Not Found',
            '/packages/oxygen', // link to package page
            '/packages?q=oxygen', // link to search page
          ],
        );
      },
    );

    testWithProfile(
      'link to search page',
      fn: () async {
        final rs = await issueGet(
          '/not-oxygen',
          headers: {
            'X-Cloud-Trace-Context': '0123456789abcdef0123456789abcdef/123;o=1',
          },
        );
        await expectHtmlResponse(
          rs,
          status: 404,
          present: [
            '404 Not Found',
            '/packages?q=not-oxygen', // link to search page
          ],
          absent: [
            '/packages/not-oxygen', // link to package page
          ],
        );
      },
    );

    testWithProfile(
      'suggests similar package and search link on /packages/<pkg> 404',
      fn: () async {
        final rs = await issueGet('/packages/fluttertitanium');
        await expectHtmlResponse(
          rs,
          status: 404,
          present: [
            '404 Not Found',
            '/packages/flutter_titanium', // link to similar package page
            '/packages?q=fluttertitanium', // link to search page
          ],
        );
      },
    );

    testWithProfile(
      'link to search page on /packages/<nonexistent> 404',
      fn: () async {
        final rs = await issueGet('/packages/not_oxygen');
        await expectHtmlResponse(
          rs,
          status: 404,
          present: [
            '404 Not Found',
            '/packages?q=not_oxygen', // link to search page
          ],
          absent: [
            'href="/packages/not_oxygen"', // link to package page
          ],
        );
      },
    );
  });

  group('CSP reporting', () {
    final emptyProfile = TestProfile(
      users: [TestUser(email: 'admin@pub.dev', likes: [])],
      defaultUser: 'admin@pub.dev',
    );

    testWithProfile(
      'HTML response contains reporting-endpoints, report-to, and report-uri in CSP',
      testProfile: emptyProfile,
      fn: () async {
        final rs = await issueGet('/');
        expect(rs.statusCode, 200);
        expect(
          rs.headers['reporting-endpoints'],
          'csp-endpoint="/api/csp-report"',
        );
        expect(
          rs.headers['content-security-policy'],
          contains('report-to csp-endpoint'),
        );
        expect(
          rs.headers['content-security-policy'],
          contains('report-uri /api/csp-report'),
        );
        final body = await expectHtmlResponse(
          rs,
          present: [
            '<meta name="color-scheme" content="light dark"/>',
            RegExp(
              r'<script src="/static/hash-[^"]+/js/dark-init\.js"></script>',
            ),
          ],
        );
        expect(
          body.indexOf('/js/dark-init.js'),
          lessThan(body.indexOf('</head>')),
        );
      },
    );

    testWithProfile(
      'force-experimental-dark sets dark-theme on html element',
      testProfile: emptyProfile,
      fn: () async {
        final rs = await issueGet('/?force-experimental-dark=1');
        await expectHtmlResponse(
          rs,
          present: [
            '<html class="dark-theme" lang="en-us">',
            '<body class="page-landing">',
          ],
          absent: ['light-theme'],
        );
      },
    );

    testWithProfile(
      'Receives valid Reporting API report',
      testProfile: emptyProfile,
      fn: () async {
        final rs = await issueHttp(
          'POST',
          '/api/csp-report',
          headers: {'content-type': 'application/reports+json'},
          body:
              '[{"type":"csp-violation","body":{"effectiveDirective":"connect-src","blockedURL":"https://example.com","documentURL":"https://pub.dev/packages/foo"}}]',
        );
        expect(rs.statusCode, 204);
      },
    );

    testWithProfile(
      'Receives valid legacy CSP report',
      testProfile: emptyProfile,
      fn: () async {
        final rs = await issueHttp(
          'POST',
          '/api/csp-report',
          headers: {'content-type': 'application/csp-report'},
          body:
              '{"csp-report":{"effective-directive":"connect-src","blocked-uri":"https://example.com","document-uri":"https://pub.dev/packages/foo"}}',
        );
        expect(rs.statusCode, 204);
      },
    );

    testWithProfile(
      'Ignores browser extension and client-side eval CSP reports cleanly',
      testProfile: emptyProfile,
      fn: () async {
        for (final blockedUrl in [
          'chrome-extension://abcdef/content.js',
          'moz-extension://abcdef/content.js',
          'inline',
          'eval',
          'wasm-eval',
          'blob',
          'blob:https://pub.dev/1234',
          'data:',
        ]) {
          final rs = await issueHttp(
            'POST',
            '/api/csp-report',
            headers: {'content-type': 'application/reports+json'},
            body:
                '[{"type":"csp-violation","body":{"effectiveDirective":"script-src","blockedURL":"$blockedUrl"}}]',
          );
          expect(rs.statusCode, 204);
        }
      },
    );

    testWithProfile(
      'Receives empty CSP report',
      testProfile: emptyProfile,
      fn: () async {
        final rs = await issueHttp('POST', '/api/csp-report', body: '');
        expect(rs.statusCode, 204);
      },
    );

    testWithProfile(
      'Rejects malformed CSP report payload',
      testProfile: emptyProfile,
      fn: () async {
        final rs = await issueHttp(
          'POST',
          '/api/csp-report',
          body: 'not a json',
        );
        expect(rs.statusCode, 400);
      },
    );

    testWithProfile(
      'Rejects oversized CSP report payload',
      testProfile: emptyProfile,
      fn: () async {
        final hugeBody = 'x' * 70000;
        final rs = await issueHttp('POST', '/api/csp-report', body: hugeBody);
        expect(rs.statusCode, 413);
      },
    );
  });

  group('sitemaps', () {
    testWithProfile(
      'sitemap.txt uses canonical URL and cache key and redirects queries',
      fn: () async {
        final origin = activeConfiguration.primarySiteUri.origin;
        final canonicalUrl = '$origin/sitemap.txt';

        final queryResponse = await issueGet('/sitemap.txt?foo=bar');
        expect(queryResponse.statusCode, 301);
        expect(queryResponse.headers['location'], canonicalUrl);
        expect(
          await cache.sitemap('https://pub.dev/sitemap.txt?foo=bar').get(),
          isNull,
        );
        expect(await cache.sitemap('$canonicalUrl?foo=bar').get(), isNull);

        final emptyQueryResponse = await issueGet('/sitemap.txt?');
        expect(emptyQueryResponse.statusCode, 301);
        expect(emptyQueryResponse.headers['location'], canonicalUrl);

        final otherHostResponse = await issueGet(
          '/sitemap.txt',
          host: 'other.example.com',
        );
        expect(otherHostResponse.statusCode, 200);
        final body = await otherHostResponse.readAsString();
        final lines = body.split('\n');
        expect(
          lines,
          containsAll(['$origin/', '$origin/help', '$origin/publishers']),
        );
        expect(lines, everyElement(startsWith('$origin/')));
        expect(body, isNot(contains('?')));
        expect(body, isNot(contains('other.example.com')));
        expect(
          await cache.sitemap('https://other.example.com/sitemap.txt').get(),
          isNull,
        );
        expect(await cache.sitemap(canonicalUrl).get(), body);

        final defaultHostResponse = await issueGet('/sitemap.txt');
        expect(defaultHostResponse.statusCode, 200);
        expect(await defaultHostResponse.readAsString(), body);
        expect(
          await cache.sitemap('https://pub.dev/sitemap.txt').get(),
          isNull,
        );
      },
    );

    testWithProfile(
      'sitemap-2.txt uses canonical URL and cache key and redirects queries',
      fn: () async {
        final origin = activeConfiguration.primarySiteUri.origin;
        final canonicalUrl = '$origin/sitemap-2.txt';

        final queryResponse = await issueGet('/sitemap-2.txt?foo=bar');
        expect(queryResponse.statusCode, 301);
        expect(queryResponse.headers['location'], canonicalUrl);
        expect(
          await cache.sitemap('https://pub.dev/sitemap-2.txt?foo=bar').get(),
          isNull,
        );
        expect(await cache.sitemap('$canonicalUrl?foo=bar').get(), isNull);

        final otherHostResponse = await issueGet(
          '/sitemap-2.txt',
          host: 'other.example.com',
        );
        expect(otherHostResponse.statusCode, 200);
        final body = await otherHostResponse.readAsString();
        final lines = body.split('\n');
        expect(lines, contains('$origin/publishers/example.com'));
        expect(lines, everyElement(startsWith('$origin/')));
        expect(body, isNot(contains('?')));
        expect(body, isNot(contains('other.example.com')));
        expect(
          await cache.sitemap('https://other.example.com/sitemap-2.txt').get(),
          isNull,
        );
        expect(await cache.sitemap(canonicalUrl).get(), body);
      },
    );
  });
}
