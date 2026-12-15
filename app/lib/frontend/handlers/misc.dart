// Copyright (c) 2019, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:clock/clock.dart';
import 'package:gcloud/storage.dart';
import 'package:googleapis/storage/v1.dart';
import 'package:http_parser/http_parser.dart';
import 'package:logging/logging.dart' show Logger;
import 'package:pub_dev/frontend/handlers/experimental.dart';
import 'package:pub_dev/shared/storage.dart';
import 'package:pub_dev/shared/utils.dart';
import 'package:shelf/shelf.dart' as shelf;

import '../../package/backend.dart';
import '../../package/name_tracker.dart';
import '../../publisher/backend.dart';
import '../../service/topics/count_topics.dart';
import '../../shared/configuration.dart';
import '../../shared/cookie_utils.dart';
import '../../shared/handlers.dart';
import '../../shared/redis_cache.dart';
import '../../shared/urls.dart' as urls;
import '../request_context.dart';
import '../static_files.dart';
import '../templates/misc.dart';
import 'cache_control.dart';

final _log = Logger('pub.handlers.misc');

/// Handles requests for /.well-known/security.txt
Future<shelf.Response> wellKnownSecurityTxtHandler(
  shelf.Request request,
) async {
  final expiresDate = clock
      .now()
      .add(Duration(days: 31))
      .toIso8601String()
      .split('T')
      .first;
  final content =
      'Contact: https://goo.gl/vulnz\n'
      'Policy: https://pub.dev/security\n'
      'Preferred-Languages: en\n'
      'Expires: ${expiresDate}T00:00:00z\n';
  return shelf.Response.ok(
    content,
    headers: CacheControl.mostlyStaticApi.headers,
  );
}

/// Handles requests for /help
/// Handles requests for /help/<article>
Future<shelf.Response> helpPageHandler(
  shelf.Request request, {
  String? article,
}) async {
  final html = renderHelpPage(article: article);
  if (html == null) {
    return notFoundHandler(request);
  }
  return htmlResponse(html);
}

/// Handles requests for /policy
Future<shelf.Response> policyPageHandler(shelf.Request request) async {
  return htmlResponse(renderPolicyPage());
}

/// Handles requests for /security
Future<shelf.Response> securityPageHandler(shelf.Request request) async {
  return htmlResponse(renderSecurityPage());
}

/// Handles requests for /readiness_check
Future<shelf.Response> readinessCheckHandler(shelf.Request request) async {
  if (nameTracker.isReady) {
    return healthCheckOkResponse();
  } else {
    return healthCheckNotReadyResponse();
  }
}

/// Handles requests for /topics
Future<shelf.Response> topicsPageHandler(shelf.Request request) async {
  Map<String, int>? topics;
  try {
    final data = await cache.topicsPageData().get(() async {
      return await storageService
          .bucket(activeConfiguration.reportsBucketName!)
          .readAsBytes(topicsJsonFileName);
    });

    topics = (utf8JsonDecoder.convert(data!) as Map<String, dynamic>)
        .cast<String, int>();
  } on FormatException catch (e, st) {
    _log.shout('Error loading topics, error:', e, st);
  } on DetailedApiRequestError catch (e, st) {
    if (e.status != 404) {
      _log.severe('Failed to load topics.json, error : ', e, st);
    }
  }

  return htmlResponse(renderTopicsPage(topics ?? {}));
}

/// Handles requests for /robots.txt
Future<shelf.Response> robotsTxtHandler(shelf.Request request) async {
  if (requestContext.blockRobots) {
    return rejectRobotsHandler(request);
  }
  final uri = request.requestedUri;
  final sitemapUri = uri.replace(path: 'sitemap.txt');
  final sitemap2Uri = uri.replace(path: 'sitemap-2.txt');
  return shelf.Response(
    200,
    body: [
      'User-agent: *',
      'Sitemap: $sitemapUri',
      'Sitemap: $sitemap2Uri',
      'Disallow: /packages?q=',
    ].join('\n'),
  );
}

/// Handles requests for /sitemap.txt
Future<shelf.Response> sitemapTxtHandler(shelf.Request request) async {
  final uri = activeConfiguration.primarySiteUri.replace(path: '/sitemap.txt');
  if (request.requestedUri.hasQuery) {
    return shelf.Response.movedPermanently(uri.toString());
  }
  final content = await cache.sitemap(uri.toString()).get(() async {
    // Google wants the return page to have < 50,000 entries and be less than
    // 50MB -  https://support.google.com/webmasters/answer/183668?hl=en
    // As of 2018-01-01, the return page is ~3,000 entries and ~140KB
    // By restricting to packages that have been updated in the last two years,
    // the count is closer to ~1,500

    final items = <String>[];
    final pages = ['/', '/help', '/publishers'];
    items.addAll(pages.map((page) => uri.replace(path: page).toString()));

    final now = clock.now();
    // Lists the packages that were updated in the past two years.
    final stream = packageBackend.sitemapPackageNames();
    await for (final p in stream) {
      // The package page is added unconditionally.
      final package = p.name;
      final pkgPath = urls.pkgPageUrl(package);
      items.add(uri.replace(path: pkgPath).toString());

      // The API documentation page is added for packages that were updated in the past year.
      // TODO(https://github.com/dart-lang/pub-dev/issues/2776): implement proper sharding of the links
      final age = now.difference(p.updatedAt);
      if (age.inDays <= 365) {
        final docPath = urls.pkgDocUrl(package, isLatest: true);
        items.add(uri.replace(path: docPath).toString());
      }
    }

    items.sort();
    return items.join('\n');
  });

  return shelf.Response.ok(content);
}

/// Handles requests for /sitemap-2.txt
Future<shelf.Response> sitemapPublishersTxtHandler(
  shelf.Request request,
) async {
  final uri = activeConfiguration.primarySiteUri.replace(
    path: '/sitemap-2.txt',
  );
  if (request.requestedUri.hasQuery) {
    return shelf.Response.movedPermanently(uri.toString());
  }
  final content = await cache.sitemap(uri.toString()).get(() async {
    final page = await publisherBackend.listPublishers();

    return page.publishers!
        .map((p) => urls.publisherUrl(p.publisherId))
        .map((s) => uri.replace(path: s).toString())
        .join('\n');
  });

  return shelf.Response.ok(content);
}

/// Handles requests for /static/* content
Future<shelf.Response> staticsHandler(shelf.Request request) async {
  // Simplifies all of '.', '..', '//'! and extracts hash parameters.
  final parsed = ParsedStaticUrl.parse(request.requestedUri);
  final staticFile = staticFileCache.getFile(parsed.filePath);
  if (staticFile != null) {
    if (isNotModified(request, staticFile.lastModified, staticFile.etag)) {
      return shelf.Response.notModified();
    }
    final acceptsGzipEncoding = request.acceptsGzipEncoding();
    final bytes = acceptsGzipEncoding
        ? staticFile.gzippedBytes
        : staticFile.bytes;
    final headers = <String, String>{
      if (acceptsGzipEncoding) HttpHeaders.contentEncodingHeader: 'gzip',
      'Vary': 'Accept-Encoding',
      HttpHeaders.contentTypeHeader: staticFile.contentType,
      HttpHeaders.contentLengthHeader: bytes.length.toString(),
      HttpHeaders.lastModifiedHeader: formatHttpDate(staticFile.lastModified),
      HttpHeaders.etagHeader: staticFile.etag,
      if (parsed.urlHash == staticFile.etag ||
          parsed.pathHash == staticFileCache.etag)
        ...CacheControl.staticFiles.headers,
    };
    return shelf.Response.ok(bytes, headers: headers);
  }
  return notFoundHandler(request);
}

/// Handles requests for /experimental
Future<shelf.Response> experimentalHandler(shelf.Request request) async {
  final flags = requestContext.experimentalFlags.combineWithQueryParams(
    request.requestedUri.queryParameters,
  );

  final clearUri = Uri(
    path: '/experimental',
    queryParameters: flags.urlParametersForToggle(),
  );
  final clearLink = flags.isEmpty ? '' : '(<a href="$clearUri">clear all</a>).';
  final publicBlock =
      '''
<ul>
  ${ExperimentalFlags.publicFlags.map((f) {
        final change = flags.isEnabled(f.name) ? '0' : '1';
        final uri = Uri(path: '/experimental', queryParameters: {f.name: change});
        return '<li><b>${f.description}</b> <a href="$uri">(toggle)</a>';
      }).join()}
</ul>
''';
  return htmlResponse(
    '''
<!doctype html>
<html>
<head>
  <meta name="robots" content="noindex" />
</head>
<body>
    <h1>Experiments</h1>
    <p>
      Experiments are not an official part of the pub.dev site.
    <p>
      They showcase features we are working on, that are not yet ready for
      deployment, and might still not:
      <ul>
      <li> work fully or as expected, 
      <li> be well documented,
      <li> have good accesibility,
      <li> have the final polished styling.
      </ul>
    <p>
      Enable experiments at your own discresion.
    <p>
      An experiment is no promise of an actual later launch of that given feature.
    <p>
      Still, feel free to provide feedback on the
      <a href="https://github.com/dart-lang/pub-dev/issues">issue tracker</a>.
      Be sure to mention what experiments were enabled.
    <p>
      Experiments enabled: <b>$flags</b><br>$clearLink
    <p>$publicBlock
    <p>
      After enabling experiments go back to <a href="/">pub.dev</a>.
</body>
</html>''',
    headers: {
      HttpHeaders.setCookieHeader: buildSetCookieValue(
        name: experimentalCookieName,
        value: flags.encodedAsCookie(),
        maxAge: experimentalCookieDuration,
      ),
      ...CacheControl.explicitlyPrivate.headers,
    },
  );
}

/// Renders a formatted response when the request points to a missing or invalid path.
shelf.Response formattedNotFoundHandler(shelf.Request request) {
  String? package;
  String? searchQuery;

  // Extract unidentified text from the request URI.
  final shouldSuggest =
      request.requestedUri.queryParameters.isEmpty &&
      request.requestedUri.pathSegments.length == 1;
  var unidentifiedText = shouldSuggest
      ? request.requestedUri.pathSegments.single.trim()
      : '';

  // may render additional content
  if (unidentifiedText.isNotEmpty) {
    final isPackage = nameTracker.hasPackage(unidentifiedText);
    if (isPackage) {
      package = unidentifiedText;
      searchQuery = unidentifiedText;
    } else {
      // somewhat normalize content
      unidentifiedText = unidentifiedText
          .replaceAll('`', '')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
      // clip long content
      if (unidentifiedText.length > 100) {
        unidentifiedText = unidentifiedText.substring(0, 100);
      }
      // require a few characters for search
      if (unidentifiedText.length > 2) {
        searchQuery = unidentifiedText;
      }
    }
  }

  return htmlResponse(
    renderFormattedNotFoundPage(
      title: default404NotFound,
      requestedPath: request.requestedUri.path,
      package: package,
      searchQuery: searchQuery,
    ),
    status: 404,
  );
}

final _cspReportLog = Logger('pub.csp_report');

final _ignoredCspSchemes = <String>[
  'chrome-extension:',
  'moz-extension:',
  'safari-extension:',
  'safari-web-extension:',
  'ms-browser-extension:',
  'resource:',
  'about:',
  'blob:',
  'data:',
];

final _ignoredCspKeywords = <String>{
  'inline',
  'eval',
  'wasm-eval',
  'blob',
  'data',
  'self',
  'ms-browser-extension',
};

bool _isIgnoredCspUri(String? uri) {
  if (uri == null || uri.isEmpty) return false;
  final lower = uri.toLowerCase();
  if (_ignoredCspKeywords.contains(lower)) return true;
  return _ignoredCspSchemes.any((scheme) => lower.startsWith(scheme));
}

bool _isAllowedDocumentOrigin(String? documentUrl) {
  if (documentUrl == null || documentUrl.isEmpty) return true;
  final uri = Uri.tryParse(documentUrl);
  if (uri == null || !uri.hasScheme) return true;
  final host = uri.host.toLowerCase();
  return host == 'pub.dev' ||
      host == 'pub.dartlang.org' ||
      host == 'localhost' ||
      host.endsWith('.pub.dev');
}

/// Handles requests for `/api/csp-report`.
///
/// Receives and logs Content Security Policy violation reports sent by browsers
/// via the Reporting API (`report-to`) or legacy `report-uri`.
Future<shelf.Response> cspReportHandler(shelf.Request request) async {
  // Guard against oversized payloads (max 64 KB).
  if (request.contentLength != null && request.contentLength! > 65536) {
    return shelf.Response(413);
  }

  final body = await request.readAsString();
  if (body.isEmpty) {
    return shelf.Response(204);
  }
  if (body.length > 65536) {
    return shelf.Response(413);
  }

  try {
    final parsed = json.decode(body);
    if (parsed is List) {
      // Reporting API payload: array of reports
      for (final item in parsed) {
        if (item is Map<String, dynamic>) {
          final reportBody = item['body'];
          if (reportBody is Map<String, dynamic>) {
            _processCspReport(
              effectiveDirective: reportBody['effectiveDirective'] as String?,
              blockedUrl: reportBody['blockedURL'] as String?,
              documentUrl: reportBody['documentURL'] as String?,
              disposition: reportBody['disposition'] as String?,
            );
          }
        }
      }
    } else if (parsed is Map<String, dynamic>) {
      // Legacy report-uri payload: {"csp-report": {...}}
      final report = parsed['csp-report'];
      if (report is Map<String, dynamic>) {
        _processCspReport(
          effectiveDirective:
              (report['effective-directive'] ?? report['violated-directive'])
                  as String?,
          blockedUrl:
              (report['blocked-uri'] ?? report['blockedURL']) as String?,
          documentUrl:
              (report['document-uri'] ?? report['documentURL']) as String?,
          disposition: report['disposition'] as String?,
        );
      }
    }
  } on FormatException catch (e) {
    _cspReportLog.fine('Invalid CSP report payload received: $e');
    return shelf.Response(400);
  }
  return shelf.Response(204);
}

void _processCspReport({
  String? effectiveDirective,
  String? blockedUrl,
  String? documentUrl,
  String? disposition,
}) {
  if (_isIgnoredCspUri(blockedUrl) || _isIgnoredCspUri(documentUrl)) {
    return;
  }
  if (!_isAllowedDocumentOrigin(documentUrl)) {
    return;
  }
  _cspReportLog.info(
    'CSP violation: effectiveDirective="$effectiveDirective" '
    'blockedURL="$blockedUrl" documentURL="$documentUrl" disposition="$disposition"',
  );
}
