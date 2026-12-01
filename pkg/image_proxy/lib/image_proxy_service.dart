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

/// Cloud Logging severity levels emitted on `stdout`.
enum Severity {
  info('INFO'),
  notice('NOTICE'),
  warning('WARNING'),
  error('ERROR');

  /// The uppercase Cloud Logging severity string.
  final String label;

  const Severity(this.label);
}

/// Writes a structured JSON log entry to `stdout`.
void log(String message, {Severity severity = Severity.notice}) {
  final object = {'severity': severity.label, 'message': message};
  stdout.writeln(json.encode(object));
}

/// Whether the proxy is running under unit tests (`IMAGE_PROXY_TESTING=true`).
bool isTesting = Platform.environment['IMAGE_PROXY_TESTING'] == 'true';

/// Per-attempt deadline covering DNS lookup, TCP/TLS handshake, response
/// headers, redirects, and body download.
Duration timeoutDelay = Duration(seconds: isTesting ? 1 : 5);

/// Overall deadline across all retry attempts for a single incoming request.
Duration totalTimeoutDelay = Duration(seconds: isTesting ? 3 : 12);

const String _successCacheControl =
    'public, max-age=3600, stale-while-revalidate=300';
const String _upstreamErrorCacheControl = 'public, max-age=300';
const String _malformedPathCacheControl = 'public, max-age=3600';
const String _expiredUrlCacheControl = 'public, max-age=86400';

/// The keys we currently allow the url to be signed with.
Map<int, Uint8List> _allowedKeys = {};

DateTime _lastAllowedKeysUpdate = DateTime.fromMillisecondsSinceEpoch(0);

/// Returns the active map of UTC midnight epoch milliseconds to daily HMAC keys.
Future<Map<int, Uint8List>> get allowedKeys async {
  await updateAllowedKeys();
  return _allowedKeys;
}

// Inspired by https://github.com/atmos/camo/blob/master/server.coffee#L39.
/// Standard security response headers attached to every proxy response.
Map<String, String> securityHeaders = {
  'X-Frame-Options': 'deny',
  'X-XSS-Protection': '1; mode=block',
  'X-Content-Type-Options': 'nosniff',
  'Content-Security-Policy':
      "default-src 'none'; img-src data:; style-src 'unsafe-inline'",
  'Strict-Transport-Security': 'max-age=31536000; includeSubDomains; preload',
};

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

/// Ensures that [allowedKeys] contains keys for today and the two surrounding
/// days.
Future<void> updateAllowedKeys() async {
  final now = DateTime.timestamp();
  if (now.difference(_lastAllowedKeysUpdate) < const Duration(minutes: 5)) {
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

/// Returns the authenticated HTTP client used for Cloud KMS calls.
Future<AuthClient> authClient() async {
  return (_apiClient ??= await retry(() async {
    return await auth.clientViaApplicationDefaultCredentials(scopes: []);
  }))!;
}

/// Computes a deterministic mock daily HMAC key for [timestamp] in tests.
Future<Uint8List> getDailySecretMock(int timestamp) async {
  return hmacSign(
    utf8.encode('fake secret'),
    utf8.encode(timestamp.toString()),
  );
}

/// Requests a derived HMAC key corresponding to [timestamp] from Cloud KMS.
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
  var answer = true;
  for (var i = 0; i < a.length; i++) {
    answer &= a[i] == b[i];
  }
  return answer;
}

Uint8List? _tryDecodeBase64Signature(String encoded) {
  try {
    return base64.decode(base64.normalize(encoded));
  } on FormatException {
    return null;
  }
}

/// The HTTP client used for requesting external images.
///
/// Uses raw `dart:io` [HttpClient] so `autoUncompress` can be disabled.
final HttpClient client = HttpClient()
  ..autoUncompress = false
  ..connectionTimeout = const Duration(seconds: 5)
  ..idleTimeout = const Duration(seconds: 15);

/// Maximum allowed proxied image payload size (10 MiB).
final int maxImageSize = 1024 * 1024 * 10;

/// Handles incoming image proxy requests.
///
/// Cacheable negative status codes (`404` and `410`) are returned for broken
/// upstream images, invalid target URLs, malformed paths, and expired daily
/// signatures so Cloud CDN caches negative results at the edge without
/// inflating load-balancer `5xx` metrics.
Future<shelf.Response> handler(shelf.Request request) async {
  try {
    if (request.method != 'GET' && request.method != 'HEAD') {
      return shelf.Response(
        HttpStatus.methodNotAllowed,
        body: 'Unsupported method',
        headers: _responseHeaders(cacheControl: 'no-store'),
      );
    }
    final segments = request.url.pathSegments;
    if (segments.length != 3) {
      return shelf.Response.notFound(
        'malformed request, ${segments.length} should be of the form <base64(hmac(url,daily_secret))>/<date>/<urlencode(url)>',
        headers: _responseHeaders(cacheControl: _malformedPathCacheControl),
      );
    }
    final signature = _tryDecodeBase64Signature(segments[0]);
    if (signature == null) {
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
      final earliestAllowedDate = keys.keys.reduce((a, b) => a < b ? a : b);
      if (date < earliestAllowedDate) {
        return shelf.Response(
          HttpStatus.gone,
          body: 'malformed request, proxy url expired',
          headers: _responseHeaders(cacheControl: _expiredUrlCacheControl),
        );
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

    Future<
      ({
        int statusCode,
        List<int> body,
        String? contentType,
        String? contentEncoding,
      })
    >
    makeRequest(
      Uri url, {
      required DateTime attemptDeadline,
      int redirectCount = 0,
    }) async {
      Duration remainingTime() {
        final remaining = attemptDeadline.difference(DateTime.timestamp());
        if (remaining <= Duration.zero) {
          throw RequestTimeoutException('No response');
        }
        return remaining;
      }

      if (redirectCount > 10) {
        throw RedirectException('Too many redirects.');
      }
      final isAllowed = await _isAllowedDestination(url).timeout(
        remainingTime(),
        onTimeout: () => throw RequestTimeoutException('No response'),
      );
      if (!isAllowed) {
        throw ProhibitedDestinationException(
          redirectCount == 0
              ? 'Prohibited proxied destination url'
              : 'Prohibited redirect destination url.',
        );
      }

      final requestFuture = client.getUrl(url);
      HttpClientRequest? upstreamRequest;
      HttpClientResponse? response;
      Timer? abortTimer;
      var completed = false;
      try {
        upstreamRequest = await requestFuture.timeout(
          remainingTime(),
          onTimeout: () {
            unawaited(requestFuture.then((r) => r.abort(), onError: (_) {}));
            throw RequestTimeoutException('No response');
          },
        );
        abortTimer = Timer(remainingTime(), () {
          upstreamRequest?.abort(RequestTimeoutException('No response'));
        });
        upstreamRequest.headers.set(
          HttpHeaders.userAgentHeader,
          'Image proxy for pub.dev. See https://github.com/dart-lang/pub-dev/tree/main/pkg/image_proxy. If you have any issues, contact support@pub.dev.',
        );
        upstreamRequest.followRedirects = false;
        response = await upstreamRequest.close().timeout(
          remainingTime(),
          onTimeout: () => throw RequestTimeoutException('No response'),
        );
        if (response.isRedirect) {
          await response.listen((_) {}).cancel();
          completed = true;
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
          abortTimer.cancel();
          return await makeRequest(
            redirectUrl,
            attemptDeadline: attemptDeadline,
            redirectCount: redirectCount + 1,
          );
        }
        switch (response.statusCode) {
          case final int statusCode && >= 500 && < 600:
            throw ServerSideException(statusCode: statusCode);
          case final int statusCode && >= 400 && < 500:
            throw ClientSideException(statusCode: statusCode);
          case final int statusCode && >= 300 && < 400:
            throw RedirectException('Unhandled redirect status $statusCode.');
        }
        final contentLength = response.contentLength;
        if (contentLength != -1 && contentLength > maxImageSize) {
          throw TooLargeException();
        }
        final body =
            await readAllBytes(
              response,
              contentLength == -1 ? maxImageSize : contentLength,
            ).timeout(
              remainingTime(),
              onTimeout: () => throw RequestTimeoutException('No response'),
            );
        completed = true;
        return (
          statusCode: response.statusCode,
          body: body,
          contentType: response.headers.value(HttpHeaders.contentTypeHeader),
          contentEncoding: response.headers.value(
            HttpHeaders.contentEncodingHeader,
          ),
        );
      } finally {
        abortTimer?.cancel();
        if (!completed) {
          try {
            upstreamRequest?.abort();
          } catch (_) {}
          try {
            await response?.listen((_) {}).cancel();
          } catch (_) {}
        }
      }
    }

    shelf.Response upstreamFailure(String body, {String? logDetail}) {
      if (logDetail != null) {
        log(
          'Upstream fetch failed for ${parsedImageUrl.authority}: $logDetail',
          severity: Severity.info,
        );
      }
      return shelf.Response.notFound(
        body,
        headers: _responseHeaders(cacheControl: _upstreamErrorCacheControl),
      );
    }

    try {
      final (:statusCode, :body, :contentType, :contentEncoding) =
          await retry(
            maxDelay: const Duration(seconds: 1),
            maxAttempts: 2,
            () => makeRequest(
              parsedImageUrl,
              attemptDeadline: DateTime.timestamp().add(timeoutDelay),
            ),
            retryIf: (e) =>
                (e is SocketException &&
                    !e.message.startsWith('Failed host lookup:')) ||
                e is HttpException ||
                e is ServerSideException,
          ).timeout(
            totalTimeoutDelay,
            onTimeout: () => throw RequestTimeoutException('No response'),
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
    } on ProhibitedDestinationException catch (e) {
      return upstreamFailure(e.message, logDetail: e.message);
    } on TooLargeException {
      return upstreamFailure('Image too large', logDetail: 'Image too large');
    } on RedirectException catch (e) {
      return upstreamFailure(e.message, logDetail: e.message);
    } on RequestTimeoutException catch (e) {
      return upstreamFailure(e.message, logDetail: 'Timed out');
    } on ServerSideException catch (e) {
      return upstreamFailure(
        'Failed to retrieve image. Status code ${e.statusCode}',
        logDetail: 'HTTP ${e.statusCode}',
      );
    } on ClientSideException catch (e) {
      return upstreamFailure(
        'Failed to retrieve image. Status code ${e.statusCode}',
        logDetail: 'HTTP ${e.statusCode}',
      );
    } on TlsException catch (e) {
      return upstreamFailure(
        'Failed to retrieve image. TLS error: ${e.message}',
        logDetail: 'TLS error (${e.runtimeType}): ${e.message}',
      );
    } on HttpException catch (e) {
      return upstreamFailure(
        'Failed to retrieve image. ${e.message}',
        logDetail: 'HttpException: ${e.message}',
      );
    } on SocketException catch (e) {
      return upstreamFailure(
        'Failed to retrieve image. ${e.message}',
        logDetail: 'SocketException: ${e.message}',
      );
    } on IOException catch (e) {
      return upstreamFailure(
        'Failed to retrieve image.',
        logDetail: 'IOException (${e.runtimeType}): $e',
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

/// Starts the HTTP server listening on `IMAGE_PROXY_PORT`, `PORT`, or `8080`.
Future<void> main(List<String> args) async {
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

/// Thrown when an upstream image exceeds [maxImageSize].
final class TooLargeException implements Exception {
  TooLargeException();
}

/// Thrown when an upstream server responds with a `5xx` status code.
final class ServerSideException implements Exception {
  final int statusCode;
  ServerSideException({required this.statusCode});
}

/// Thrown when an upstream server responds with a `4xx` status code.
final class ClientSideException implements Exception {
  final int statusCode;
  ClientSideException({required this.statusCode});
}

/// Thrown when an upstream redirect chain is invalid or exceeds 10 hops.
final class RedirectException implements Exception {
  final String message;
  RedirectException(this.message);
}

/// Thrown when a destination URL resolves to a prohibited host or IP range.
final class ProhibitedDestinationException implements Exception {
  final String message;
  ProhibitedDestinationException(this.message);
}

/// Thrown when fetching an upstream image exceeds [timeoutDelay] or
/// [totalTimeoutDelay].
final class RequestTimeoutException implements Exception {
  final String message;
  RequestTimeoutException(this.message);
}

/// Computes the HMAC-SHA256 digest of [imageUrlBytes] under [key].
Uint8List hmacSign(Uint8List key, Uint8List imageUrlBytes) {
  return Hmac(sha256, key).convert(imageUrlBytes).bytes as Uint8List;
}

/// Reads all bytes from [stream], throwing [TooLargeException] if total length
/// exceeds [maxBytes].
Future<Uint8List> readAllBytes(Stream<List<int>> stream, int maxBytes) async {
  final builder = BytesBuilder(copy: false);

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
/// 2. Rejects internal hostnames such as `metadata.google.internal`,
///    `.internal` suffixes, `.local` suffixes (mDNS), and `169.254.169.254`.
/// 3. Rejects `localhost` and `.localhost` hostnames unless [isTesting] is
///    enabled.
/// 4. Resolves the host of [url] via DNS and rejects the destination if any
///    resolved IP address matches [isProhibitedAddress] (allowing loopback
///    addresses when [isTesting] is `true`).
///
/// Propagates [SocketException] when DNS resolution fails so broken domains
/// fail immediately without attempting a second lookup in [HttpClient.getUrl].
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
  final addresses = await InternetAddress.lookup(host);
  if (addresses.isEmpty) {
    return false;
  }
  for (final address in addresses) {
    if (isProhibitedAddress(address)) {
      if (isTesting && address.isLoopback) {
        // Allow loopback in unit tests.
      } else {
        return false;
      }
    }
  }
  return true;
}
