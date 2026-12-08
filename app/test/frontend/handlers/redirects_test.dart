// Copyright (c) 2018, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:gcloud/service_scope.dart' as ss;
import 'package:pub_dev/frontend/handlers/redirects.dart';
import 'package:pub_dev/shared/configuration.dart';
import 'package:pub_dev/shared/urls.dart';
import 'package:test/test.dart';

import '../../shared/handlers_test_utils.dart';
import '../../shared/test_services.dart';
import '_utils.dart';

void main() {
  group('redirects', () {
    testWithProfile(
      'pub.dartlang.org',
      fn: () async {
        Future<void> testRedirect(String path) async {
          await expectRedirectResponse(
            await issueGet(path, host: 'pub.dartlang.org'),
            '$siteRoot$path',
          );
        }

        await testRedirect('/');
        await testRedirect('/packages');
        await testRedirect('/packages/pana');
        await testRedirect('/flutter');
        await testRedirect('/web');
      },
    );

    testWithProfile(
      'dartdocs.org redirect',
      fn: () async {
        await expectRedirectResponse(
          await issueGet('/documentation/pkg/latest/', host: 'dartdocs.org'),
          '$siteRoot/documentation/pkg/latest/',
        );
      },
    );

    testWithProfile(
      'www.dartdocs.org redirect',
      fn: () async {
        await expectRedirectResponse(
          await issueGet(
            '/documentation/pkg/latest/',
            host: 'www.dartdocs.org',
          ),
          '$siteRoot/documentation/pkg/latest/',
        );
      },
    );

    testWithProfile(
      '/doc',
      fn: () async {
        for (final path in redirectPaths.keys) {
          final redirectUrl =
              'https://dart.dev/tools/pub/${redirectPaths[path]}';
          if (path.endsWith('/')) {
            await expectRedirectResponse(
              await issueGet(path),
              'https://pub.dev/doc',
            );
          } else {
            await expectNotFoundResponse(await issueGet(path));
          }
          await expectRedirectResponse(
            await issueGet(path, host: 'pub.dartlang.org'),
            redirectUrl,
          );
        }
      },
    );

    testWithProfile(
      '/flutter/plugins',
      fn: () async {
        await expectRedirectResponse(
          await issueGet('/flutter/plugins', host: 'pub.dartlang.org'),
          'https://pub.dev/flutter/packages',
        );
        await expectNotFoundResponse(await issueGet('/flutter/plugins'));
      },
    );

    testWithProfile(
      '/flutter/packages',
      fn: () async {
        await expectRedirectResponse(
          await issueGet('/flutter/packages'),
          '/packages?q=sdk%3Aflutter',
        );
      },
    );

    testWithProfile(
      '/flutter/favorites',
      fn: () async {
        await expectRedirectResponse(
          await issueGet('/flutter/favorites'),
          '/packages?q=is%3Aflutter-favorite',
        );
      },
    );

    testWithProfile(
      '/search?q=foobar',
      fn: () async {
        await expectRedirectResponse(
          await issueGet('/search?q=foobar', host: 'pub.dartlang.org'),
          '$siteRoot/packages?q=foobar',
        );
        await expectNotFoundResponse(await issueGet('/search?q=foobar'));
      },
    );

    testWithProfile(
      '/search?q=foobar&page=2',
      fn: () async {
        await expectRedirectResponse(
          await issueGet('/search?q=foobar&page=2', host: 'pub.dartlang.org'),
          '$siteRoot/packages?q=foobar&page=2',
        );
        await expectNotFoundResponse(await issueGet('/search?q=foobar&page=2'));
      },
    );

    testWithProfile(
      '/server',
      fn: () async {
        await expectRedirectResponse(
          await issueGet('/server', host: 'pub.dartlang.org'),
          '$siteRoot/',
        );
        await expectNotFoundResponse(await issueGet('/server'));
      },
    );

    testWithProfile(
      '/server/packages with parameters',
      fn: () async {
        await expectRedirectResponse(
          await issueGet('/server/packages?sort=top', host: 'pub.dartlang.org'),
          '$siteRoot/packages?sort=top',
        );
        await expectNotFoundResponse(
          await issueGet('/server/packages?sort=top'),
        );
      },
    );

    testWithProfile(
      '/server/packages',
      fn: () async {
        await expectRedirectResponse(
          await issueGet('/server/packages', host: 'pub.dartlang.org'),
          '$siteRoot/packages',
        );
        await expectNotFoundResponse(await issueGet('/server/packages'));
      },
    );

    testWithProfile(
      '/packages/flutter - redirect',
      fn: () async {
        await expectRedirectResponse(
          await issueGet('/packages/flutter'),
          'https://api.flutter.dev/',
        );
      },
    );

    testWithProfile(
      '/packages/flutter/versions/* - redirect',
      fn: () async {
        await expectRedirectResponse(
          await issueGet('/packages/flutter/versions/0.20.0'),
          'https://api.flutter.dev/',
        );
      },
    );

    testWithProfile(
      'search canonicalization: topic name',
      fn: () async {
        await expectRedirectResponse(
          await issueGet('/packages?q=topic%3Awidgets'),
          '/packages?q=topic%3Awidget',
        );
      },
    );

    testWithProfile(
      'search canonicalization: topic shortcut',
      fn: () async {
        await expectRedirectResponse(
          await issueGet('/packages?q=%23hash'),
          '/packages?q=topic%3Ahash',
        );
      },
    );

    testWithProfile(
      'appspot.com non-versioned and stale version hosts redirect to primary site',
      fn: () async {
        final expectedBase = activeConfiguration.primarySiteUri.origin;
        Future<void> expectPermanentRedirect(
          String path, {
          required String host,
          String? base,
          String method = 'GET',
        }) async {
          final rs = await issueHttp(method, path, host: host);
          expect(rs.statusCode, 301, reason: '$method https://$host$path');
          expect(rs.headers['location'], '${base ?? expectedBase}$path');
          expect(rs.headers['cache-control'], contains('no-store'));
          expect(await rs.readAsString(), '');
        }

        const staleHosts = [
          'dartlang-pub.appspot.com',
          '8.dartlang-pub.appspot.com',
          'www.8.dartlang-pub.appspot.com',
          'buildbot-dart-2015-04-22-dot-dartlang-pub.appspot.com',
          '20261117t125500-dot-dartlang-pub.appspot.com',
        ];
        for (final host in staleHosts) {
          await expectPermanentRedirect('/', host: host);
          await expectPermanentRedirect('/packages/oxygen', host: host);
          await expectPermanentRedirect('/packages?q=retry', host: host);
          await expectPermanentRedirect(
            '/documentation/oxygen/latest/index.json',
            host: host,
          );
          await expectPermanentRedirect(
            '/documentation/oxygen/latest/package.tar.gz',
            host: host,
          );
          await expectPermanentRedirect(
            '/packages/oxygen',
            host: host,
            method: 'HEAD',
          );
        }

        // Non-GET/HEAD non-API requests use 303 See Other.
        await expectRedirectResponse(
          await issueHttp(
            'POST',
            '/report',
            host: '8.dartlang-pub.appspot.com',
          ),
          '$expectedBase/report',
        );

        // /robots.txt rejects robots instead of redirecting to pub.dev/robots.txt.
        final robotsRs = await issueGet(
          '/robots.txt',
          host: '8.dartlang-pub.appspot.com',
        );
        expect(robotsRs.statusCode, 200);
        expect(await robotsRs.readAsString(), contains('Disallow: /'));

        // Health checks, /api/* (including soft-routed task workers), and
        // legacy /packages/*.tar.gz archive downloads are never redirected to
        // primarySiteUri by the appspot host guard.
        for (final checkPath in ['/liveness_check', '/readiness_check']) {
          final rs = await issueGet(
            checkPath,
            host: 'dartlang-pub.appspot.com',
          );
          expect(rs.statusCode, 200, reason: checkPath);
        }

        final apiPkgRs = await issueGet(
          '/api/packages/oxygen',
          host: '20261117t125500-dot-dartlang-pub.appspot.com',
        );
        expect(apiPkgRs.statusCode, 200);

        final taskUploadRs = await issueHttp(
          'POST',
          '/api/tasks/oxygen/1.0.0/upload',
          host: '20261117t125500-dot-dartlang-pub.appspot.com',
        );
        expect(taskUploadRs.statusCode, 401);

        final legacyArchiveRs = await issueGet(
          '/packages/oxygen/versions/1.0.0.tar.gz',
          host: 'dartlang-pub.appspot.com',
        );
        expect(legacyArchiveRs.statusCode, 303);
        expect(
          legacyArchiveRs.headers['location'],
          '/api/archives/oxygen-1.0.0.tar.gz',
        );
      },
    );

    testWithProfile(
      'appspot.com allows current defaultServiceBaseUrl and respects primarySiteUri',
      fn: () async {
        // Production config: redirects stale hosts to https://pub.dev without
        // default port :443 while allowing current defaultServiceBaseUrl.
        await ss.fork(() async {
          registerActiveConfiguration(
            Configuration.test(
              primarySiteUri: Uri.parse('https://pub.dev/'),
              defaultServiceBaseUrl:
                  'https://20261201t104800-dot-dartlang-pub.appspot.com',
            ),
          );

          final liveProdRs = await issueGet(
            '/packages/oxygen',
            host: '20261201t104800-dot-dartlang-pub.appspot.com',
          );
          expect(liveProdRs.statusCode, 200);

          final staleProdRs = await issueGet(
            '/documentation/oxygen/latest/index.json',
            host: '8.dartlang-pub.appspot.com',
          );
          expect(staleProdRs.statusCode, 301);
          expect(
            staleProdRs.headers['location'],
            'https://pub.dev/documentation/oxygen/latest/index.json',
          );
        });

        await ss.fork(() async {
          registerActiveConfiguration(
            Configuration.test(
              primarySiteUri: Uri.parse('https://staging.pub.dev'),
              defaultServiceBaseUrl:
                  'https://20261201t104800-dot-dartlang-pub-dev.appspot.com',
            ),
          );

          // Current version's own defaultServiceBaseUrl works for pub_worker,
          // ./ops deployment test, and operator previews.
          final liveVerRs = await issueGet(
            '/packages/oxygen',
            host: '20261201t104800-dot-dartlang-pub-dev.appspot.com',
          );
          expect(liveVerRs.statusCode, 200);

          // Other *.appspot.com aliases redirect to staging.pub.dev.
          final staleStagingRs = await issueGet(
            '/packages/oxygen',
            host: 'www.dartlang-pub-dev.appspot.com',
          );
          expect(staleStagingRs.statusCode, 301);
          expect(
            staleStagingRs.headers['location'],
            'https://staging.pub.dev/packages/oxygen',
          );
        });

        // No redirect loop when primarySiteUri itself is on *.appspot.com.
        await ss.fork(() async {
          registerActiveConfiguration(
            Configuration.test(
              primarySiteUri: Uri.parse('https://custom-pub.appspot.com'),
            ),
          );
          final selfRs = await issueGet(
            '/packages/oxygen',
            host: 'custom-pub.appspot.com',
          );
          expect(selfRs.statusCode, 200);
        });
      },
    );

    testWithProfile(
      'trailing slash normalization stays on same host',
      fn: () async {
        await expectRedirectResponse(
          await issueGet('/packages/oxygen/'),
          'https://pub.dev/packages/oxygen',
        );
        await expectRedirectResponse(
          await issueGet('/unknown-path/?q=1'),
          'https://pub.dev/unknown-path?q=1',
        );
        await expectRedirectResponse(
          await issueGet('/foo%20bar/'),
          'https://pub.dev/foo%20bar',
        );
        await expectRedirectResponse(
          await issueGet('/%5Cexample.com/'),
          'https://pub.dev/example.com',
        );
        await expectRedirectResponse(
          await issueGet('/%5C@example.com/'),
          'https://pub.dev/@example.com',
        );
        await expectRedirectResponse(
          await issueGet('/%5Cfoo:bar/'),
          'https://pub.dev/foo:bar',
        );
      },
    );

    testWithProfile(
      '/sign-in rejects invalid go parameter',
      fn: () async {
        await expectNotFoundResponse(
          await issueGet('/sign-in?go=%2F%09%2Fexample.com'),
        );
        await expectNotFoundResponse(
          await issueGet('/sign-in?go=%2F%255Cexample.com%3Fa%3D1'),
        );
        await expectNotFoundResponse(
          await issueGet('/sign-in?go=%2F%255Cexample.com%2F%3Fa%3D1'),
        );
      },
    );
  });
}
