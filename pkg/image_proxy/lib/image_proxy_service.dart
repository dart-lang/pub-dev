// Copyright (c) 2025, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:googleapis/cloudkms/v1.dart' as kms;
import 'package:googleapis_auth/auth_io.dart' as auth;
import 'package:googleapis_auth/googleapis_auth.dart';
import 'package:retry/retry.dart';
import 'package:shelf/shelf.dart' as shelf;
import 'package:shelf/shelf_io.dart';

import 'prohibited_addresses.dart';

enum Severity {
  notice,
  info,
  warning,
  error;

  String get name {
    switch (this) {
      case Severity.notice:
        return 'NOTICE';
      case Severity.warning:
        return 'WARNING';
      case Severity.error:
        return 'ERROR';
      case Severity.info:
        return 'INFO';
    }
  }
}

void log(String message, {Severity severity = Severity.notice}) {
  final object = {'severity': severity.name, 'message': message};
  stdout.writeln(json.encode(object));
}

bool isTesting = Platform.environment['IMAGE_PROXY_TESTING'] == 'true';

Duration timeoutDelay = Duration(seconds: isTesting ? 1 : 8);

const String _successCacheControl =
    'public, max-age=3600, stale-while-revalidate=300';
const String _upstreamErrorCacheControl = 'public, max-age=300';
const String _malformedPathCacheControl = 'public, max-age=3600';
const String _expiredUrlCacheControl = 'public, max-age=86400';

Map<String, String> _responseHeaders({
  String? cacheControl,
  String? contentType,
  String? contentEncoding,
}) => {
  'Cache-Control': ?cacheControl,
  'content-type': ?contentType,
  'content-encoding': ?contentEncoding,
  ...securityHeaders,
};

/// The keys we currently allow the url to be signed with.
Map<int, Uint8List> _allowedKeys = {};

DateTime _lastAllowedKeysUpdate = DateTime.fromMillisecondsSinceEpoch(0);

Future<Map<int, Uint8List>> get allowedKeys async {
  await updateAllowedKeys();
  return _allowedKeys;
}

// Inspired by https://github.com/atmos/camo/blob/master/server.coffee#L39.
Map<String, String> securityHeaders = {
  'X-Frame-Options': 'deny',
  'X-XSS-Protection': '1; mode=block',
  'X-Content-Type-Options': 'nosniff',
  'Content-Security-Policy':
      "default-src 'none'; img-src data:; style-src 'unsafe-inline'",
  'Strict-Transport-Security': 'max-age=31536000; includeSubDomains; preload',
};

/// Ensure that [allowedKeys] contains keys for today and the two surrounding
/// days.
Future<void> updateAllowedKeys() async {
  final now = DateTime.timestamp();
  if (now.difference(_lastAllowedKeysUpdate) < Duration(minutes: 5)) {
    return;
  }
  final yesterday = DateTime.utc(now.year, now.month, now.day - 1);
  final today = DateTime.utc(now.year, now.month, now.day);
  final tomorrow = DateTime.utc(now.year, now.month, now.day + 1);

  for (final d in [yesterday, today, tomorrow]) {
    if (!_allowedKeys.containsKey(d.millisecondsSinceEpoch)) {
      _allowedKeys[d.millisecondsSinceEpoch] = isTesting
          ? await getDailySecretMock(d.millisecondsSinceEpoch)
          : await getDailySecret(d.millisecondsSinceEpoch);
      log(
        'Generating new key for ${d.toIso8601String()} using ${Platform.environment['HMAC_KEY_ID']}',
      );
    }
  }
  while (_allowedKeys.length > 3) {
    final dates = _allowedKeys.keys.toList()..sort();
    _allowedKeys.remove(dates.first);
  }
  assert(_allowedKeys.length == 3);
  _lastAllowedKeysUpdate = now;
}

auth.AuthClient? _apiClient;

/// The client used for communicating with the google apis.
Future<AuthClient> authClient() async {
  return (_apiClient ??= await retry(() async {
    return await auth.clientViaApplicationDefaultCredentials(scopes: []);
  }))!;
}

Future<Uint8List> getDailySecretMock(int timestamp) async {
  return hmacSign(
    utf8.encode('fake secret'),
    utf8.encode(timestamp.toString()),
  );
}

/// Requests a derived hmac key corresponding to [timestamp].
Future<Uint8List> getDailySecret(int timestamp) async {
  final api = kms.CloudKMSApi(await authClient());
  final response = await api
      .projects
      .locations
      .keyRings
      .cryptoKeys
      .cryptoKeyVersions
      .macSign(
        kms.MacSignRequest()..dataAsBytes = utf8.encode(timestamp.toString()),
        Platform.environment['HMAC_KEY_ID']!,
      );
  return response.macAsBytes as Uint8List;
}

bool _constantTimeEquals(Uint8List a, Uint8List b) {
  if (a.length != b.length) return false;
  bool answer = true;
  for (var i = 0; i < a.length; i++) {
    answer &= a[i] == b[i];
  }
  return answer;
}

// The client used for requesting the images.
// Using raw dart:io client such that we can disable autoUncompress.
final HttpClient client = HttpClient()
  ..autoUncompress = false
  ..connectionTimeout = Duration(seconds: 10)
  ..idleTimeout = Duration(seconds: 15);

final maxImageSize = 1024 * 1024 * 10; // At most 10 MB.

Future<shelf.Response> handler(shelf.Request request) async {
  try {
    if (request.method != 'GET' && request.method != 'HEAD') {
      return shelf.Response(
        HttpStatus.methodNotAllowed,
        body: 'Unsupported method',
        headers: {
          'Allow': 'GET, HEAD',
          ..._responseHeaders(cacheControl: 'no-store'),
        },
      );
    }
    final segments = request.url.pathSegments;
    if (segments.length != 3) {
      return shelf.Response.notFound(
        'malformed request, ${segments.length} should be of the form <base64(hmac(url,daily_secret))>/<date>/<urlencode(url)>',
        headers: _responseHeaders(cacheControl: _malformedPathCacheControl),
      );
    }
    final Uint8List signature;
    try {
      signature = base64Decode(segments[0]);
    } on FormatException catch (_) {
      return shelf.Response.notFound(
        'malformed request, could not decode mac signature',
        headers: _responseHeaders(cacheControl: _malformedPathCacheControl),
      );
    }
    final date = int.tryParse(segments[1]);
    if (date == null) {
      return shelf.Response.notFound(
        'malformed request, missing date',
        headers: _responseHeaders(cacheControl: _malformedPathCacheControl),
      );
    }
    final keys = await allowedKeys;
    final secret = keys[date];
    if (secret == null) {
      if (keys.isNotEmpty) {
        final earliestAllowedDate = keys.keys.reduce((a, b) => a < b ? a : b);
        if (date < earliestAllowedDate) {
          return shelf.Response(
            HttpStatus.gone,
            body: 'malformed request, proxy url expired',
            headers: _responseHeaders(cacheControl: _expiredUrlCacheControl),
          );
        }
      }
      return shelf.Response.badRequest(
        body: 'malformed request, proxy url expired',
        headers: _responseHeaders(cacheControl: 'no-store'),
      );
    }

    final imageUrl = segments[2];
    if (imageUrl.length > 1024) {
      return shelf.Response.notFound(
        'proxied url too long',
        headers: _responseHeaders(cacheControl: _malformedPathCacheControl),
      );
    }
    final imageUrlBytes = utf8.encode(imageUrl);

    if (!_constantTimeEquals(hmacSign(secret, imageUrlBytes), signature)) {
      return shelf.Response.unauthorized('Bad hmac', headers: securityHeaders);
    }
    final Uri parsedImageUrl;
    try {
      parsedImageUrl = Uri.parse(imageUrl);
    } on FormatException catch (e) {
      return shelf.Response.notFound(
        'Malformed proxied url $e',
        headers: _responseHeaders(cacheControl: _malformedPathCacheControl),
      );
    }
    if (!(await _isAllowedDestination(parsedImageUrl))) {
      return shelf.Response.notFound(
        'Prohibited proxied destination url',
        headers: _responseHeaders(cacheControl: _upstreamErrorCacheControl),
      );
    }

    Future<
      ({
        int statusCode,
        List<int> body,
        String? contentType,
        String? contentEncoding,
      })
    >
    makeRequest(Uri url, {int redirectCount = 0}) async {
      stderr.writeln('Requesting $url');
      if (redirectCount > 10) {
        throw RedirectException('Too many redirects.');
      }
      final request = await client.getUrl(url);
      final timeout = Timer(timeoutDelay, () {
        request.abort(RequestTimeoutException('No response'));
      });
      HttpClientResponse? response;
      try {
        request.headers.add(
          'user-agent',
          'Image proxy for pub.dev. See https://github.com/dart-lang/pub-dev/pkg/image-proxy. If you have any issues, contact support@pub.dev.',
        );
        request.followRedirects = false;
        response = await request.close();
        if (response.isRedirect) {
          await response.listen((_) => null).cancel();
          final location = response.headers.value(HttpHeaders.locationHeader);
          if (location == null) {
            throw RedirectException('No location header in redirect.');
          }
          final Uri redirectUrl;
          try {
            redirectUrl = url.resolve(location);
          } on FormatException {
            throw RedirectException('Malformed redirect location.');
          }
          if (!(await _isAllowedDestination(redirectUrl))) {
            throw RedirectException('Prohibited redirect destination url.');
          }
          return await makeRequest(
            redirectUrl,
            redirectCount: redirectCount + 1,
          );
        }
        switch (response.statusCode) {
          case final int statusCode && >= 500 && < 600:
            throw ServerSideException(statusCode: statusCode);
          case final int statusCode && >= 400 && < 500:
            throw ClientSideException(statusCode: statusCode);
          case final int statusCode && >= 300 && < 400:
            throw ServerSideException(statusCode: statusCode);
        }
        final contentLength = response.contentLength;
        if (contentLength != -1 && contentLength > maxImageSize) {
          throw TooLargeException();
        }
        return (
          statusCode: response.statusCode,
          body:
              await readAllBytes(
                response,
                contentLength == -1 ? maxImageSize : contentLength,
              ).timeout(
                timeoutDelay,
                onTimeout: () {
                  throw RequestTimeoutException('No response');
                },
              ),
          contentType: response.headers.value('content-type'),
          contentEncoding: response.headers.value('content-encoding'),
        );
      } finally {
        timeout.cancel();
        try {
          // Attempt closing resources
          request.abort();
          await response?.listen((_) => null).cancel();
        } catch (_) {}
      }
    }

    try {
      final (:statusCode, :body, :contentType, :contentEncoding) = await retry(
        maxDelay: timeoutDelay,
        maxAttempts: isTesting ? 2 : 8,
        () => makeRequest(parsedImageUrl),
        retryIf: (e) =>
            e is SocketException ||
            e is HttpException ||
            e is ServerSideException,
      );

      return shelf.Response(
        statusCode,
        body: body,
        headers: _responseHeaders(
          cacheControl: _successCacheControl,
          contentType: contentType,
          contentEncoding: contentEncoding,
        ),
      );
    } on TooLargeException {
      return shelf.Response.notFound(
        'Image too large',
        headers: _responseHeaders(cacheControl: _upstreamErrorCacheControl),
      );
    } on RedirectException catch (e) {
      return shelf.Response.notFound(
        e.message,
        headers: _responseHeaders(cacheControl: _upstreamErrorCacheControl),
      );
    } on RequestTimeoutException catch (e) {
      return shelf.Response.notFound(
        e.message,
        headers: _responseHeaders(cacheControl: _upstreamErrorCacheControl),
      );
    } on ServerSideException catch (e) {
      return shelf.Response.notFound(
        'Failed to retrieve image. Status code ${e.statusCode}',
        headers: _responseHeaders(cacheControl: _upstreamErrorCacheControl),
      );
    } on ClientSideException catch (e) {
      return shelf.Response.notFound(
        'Failed to retrieve image. Status code ${e.statusCode}',
        headers: _responseHeaders(cacheControl: _upstreamErrorCacheControl),
      );
    } on TlsException catch (e) {
      return shelf.Response.notFound(
        'Failed to retrieve image. TLS error: ${e.message}',
        headers: _responseHeaders(cacheControl: _upstreamErrorCacheControl),
      );
    } on HttpException catch (e) {
      return shelf.Response.notFound(
        'Failed to retrieve image. ${e.message}',
        headers: _responseHeaders(cacheControl: _upstreamErrorCacheControl),
      );
    } on SocketException catch (e) {
      return shelf.Response.notFound(
        'Failed to retrieve image. ${e.message}',
        headers: _responseHeaders(cacheControl: _upstreamErrorCacheControl),
      );
    } on IOException {
      return shelf.Response.notFound(
        'Failed to retrieve image.',
        headers: _responseHeaders(cacheControl: _upstreamErrorCacheControl),
      );
    }
  } catch (e, st) {
    log('Uncaught error: $e\n$st', severity: Severity.error);
    return shelf.Response.internalServerError(
      body: 'Failed to retrieve image. Internal error.',
      headers: securityHeaders,
    );
  }
}

void main(List<String> args) async {
  final server = await serve(
    handler,
    InternetAddress.anyIPv6,
    int.tryParse(
          Platform.environment['IMAGE_PROXY_PORT'] ??
              Platform.environment['PORT'] ??
              '',
        ) ??
        8080,
  );
  log('Serving image proxy on port ${server.port}');
}

class TooLargeException implements Exception {
  TooLargeException();
}

class ServerSideException implements Exception {
  int statusCode;
  ServerSideException({required this.statusCode});
}

final class ClientSideException implements Exception {
  final int statusCode;
  ClientSideException({required this.statusCode});
}

class RedirectException implements Exception {
  String message;
  RedirectException(this.message);
}

class RequestTimeoutException implements Exception {
  String message;
  RequestTimeoutException(this.message);
}

Uint8List hmacSign(Uint8List key, Uint8List imageUrlBytes) {
  return Hmac(sha256, key).convert(imageUrlBytes).bytes as Uint8List;
}

Future<Uint8List> readAllBytes(Stream<List<int>> stream, int maxBytes) async {
  final builder = BytesBuilder();

  await for (final chunk in stream) {
    if (builder.length + chunk.length > maxBytes) {
      throw TooLargeException();
    }
    builder.add(chunk);
  }
  return builder.takeBytes();
}

/// Verifies whether [url] is a safe destination for proxying.
///
/// Checks performed:
/// 1. Requires `http` or `https` URLs with a non-empty authority, a valid TCP
///    port (`1..65535`), and no `%` or trailing dot in the hostname (e.g.
///    `img.shields.io.` or `metadata.google.internal.`). URL fragments (such as
///    `#gh-dark-mode-only`) are permitted.
/// 2. Rejects internal hostnames such as `metadata.google.internal`, `.internal` suffixes,
///    `.local` suffixes (mDNS), and cloud metadata IP string `169.254.169.254`.
/// 3. Rejects `localhost` and `.localhost` hostnames unless isTesting is enabled.
/// 4. Resolves the host of [url] via DNS and rejects the destination if any resolved IP address
///    matches [isProhibitedAddress]. When isTesting is `true`, loopback IP addresses
///    are permitted so unit tests can run against local test servers.
///
/// If DNS resolution throws a [SocketException], this function returns `true` so that
/// the caller's HTTP client can attempt connection and throw its expected DNS error.
Future<bool> _isAllowedDestination(Uri url) async {
  if (!(url.isScheme('http') || url.isScheme('https'))) {
    return false;
  }
  if (!url.hasAuthority) {
    return false;
  }
  if (url.port <= 0 || url.port > 65535) {
    return false;
  }
  final host = url.host.toLowerCase();
  if (host.isEmpty || host.endsWith('.') || host.contains('%')) {
    return false;
  }
  if (host == 'metadata.google.internal' ||
      host.endsWith('.internal') ||
      host.endsWith('.local') ||
      host == '169.254.169.254') {
    return false;
  }
  if (!isTesting) {
    if (host == 'localhost' || host.endsWith('.localhost')) {
      return false;
    }
  }
  try {
    final addresses = await InternetAddress.lookup(host);
    for (final address in addresses) {
      if (isProhibitedAddress(address)) {
        if (isTesting && address.isLoopback) {
          // Allow loopback in unit tests
        } else {
          return false;
        }
      }
    }
  } on SocketException {
    // If DNS lookup fails, allow through so client.getUrl throws expected DNS error
  }
  return true;
}
