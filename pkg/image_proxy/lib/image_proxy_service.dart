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

final bool isTesting = Platform.environment['IMAGE_PROXY_TESTING'] == 'true';

final Duration timeoutDelay = Duration(seconds: isTesting ? 2 : 10);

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
  ..connectionTimeout = const Duration(seconds: 5)
  ..idleTimeout = const Duration(seconds: 15);

final maxImageSize = 1024 * 1024 * 10; // At most 10 MB.

Future<shelf.Response> handler(shelf.Request request) async {
  try {
    if (request.method != 'GET') {
      return shelf.Response.notFound(
        'Unsupported method',
        headers: securityHeaders,
      );
    }
    final segments = request.url.pathSegments;
    if (segments.length != 3) {
      return shelf.Response.badRequest(
        body:
            'malformed request, ${segments.length} should be of the form <base64(hmac(url,daily_secret))>/<date>/<urlencode(url)>',
        headers: securityHeaders,
      );
    }
    final Uint8List signature;
    try {
      signature = base64Decode(segments[0]);
    } on FormatException catch (_) {
      return shelf.Response.badRequest(
        body: 'malformed request, could not decode mac signature',
        headers: securityHeaders,
      );
    }
    final date = int.tryParse(segments[1]);
    if (date == null) {
      return shelf.Response.badRequest(
        body: 'malformed request, missing date',
        headers: securityHeaders,
      );
    }
    final secret = (await allowedKeys)[date];
    if (secret == null) {
      return shelf.Response.badRequest(
        body: 'malformed request, proxy url expired',
        headers: securityHeaders,
      );
    }

    final imageUrl = segments[2];
    if (imageUrl.length > 1024) {
      return shelf.Response.badRequest(
        body: 'proxied url too long',
        headers: securityHeaders,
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
      return shelf.Response.badRequest(
        body: 'Malformed proxied url $e',
        headers: securityHeaders,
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
      required DateTime deadline,
      int redirectCount = 0,
    }) async {
      Duration remainingTime() {
        final remaining = deadline.difference(DateTime.timestamp());
        if (remaining <= Duration.zero) {
          throw RequestTimeoutException('No response');
        }
        return remaining;
      }

      stderr.writeln('Requesting $url');
      if (redirectCount > 10) {
        throw RedirectException('Too many redirects.');
      }
      final dnsTimeout = remainingTime();
      final isAllowed = await _isAllowedDestination(url).timeout(
        dnsTimeout,
        onTimeout: () => throw RequestTimeoutException('No response'),
      );
      if (!isAllowed) {
        throw ProhibitedDestinationException(
          redirectCount == 0
              ? 'Prohibited proxied destination url'
              : 'Prohibited redirect destination url.',
        );
      }
      final connectTimeout = remainingTime();
      final requestFuture = client.getUrl(url);
      HttpClientRequest? upstreamRequest;
      HttpClientResponse? response;
      var responseListened = false;
      try {
        upstreamRequest = await requestFuture.timeout(
          connectTimeout,
          onTimeout: () {
            unawaited(requestFuture.then((r) => r.abort(), onError: (_) {}));
            throw RequestTimeoutException('No response');
          },
        );
        upstreamRequest.headers.add(
          'user-agent',
          'Image proxy for pub.dev. See https://github.com/dart-lang/pub-dev/pkg/image-proxy. If you have any issues, contact support@pub.dev.',
        );
        upstreamRequest.followRedirects = false;
        final headersTimeout = remainingTime();
        response = await upstreamRequest.close().timeout(
          headersTimeout,
          onTimeout: () => throw RequestTimeoutException('No response'),
        );
        if (response.isRedirect) {
          responseListened = true;
          await response.listen(null).cancel();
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
          return await makeRequest(
            redirectUrl,
            deadline: deadline,
            redirectCount: redirectCount + 1,
          );
        }
        switch (response.statusCode) {
          case final int statusCode && >= 500 && < 600:
            throw ServerSideException(statusCode: statusCode);
          case final int statusCode && >= 300 && < 400:
            throw ServerSideException(statusCode: statusCode);
        }
        final contentLength = response.contentLength;
        if (contentLength != -1 && contentLength > maxImageSize) {
          throw TooLargeException();
        }
        final bodyTimeout = remainingTime();
        responseListened = true;
        final body = await readAllBytes(
          response,
          contentLength == -1 ? maxImageSize : contentLength,
          timeout: bodyTimeout,
        );
        return (
          statusCode: response.statusCode,
          body: body,
          contentType: response.headers.value('content-type'),
          contentEncoding: response.headers.value('content-encoding'),
        );
      } finally {
        if (!responseListened) {
          try {
            upstreamRequest?.abort();
          } catch (_) {}
          try {
            await response?.listen(null).cancel();
          } catch (_) {}
        }
      }
    }

    try {
      final deadline = DateTime.timestamp().add(timeoutDelay);
      final (:statusCode, :body, :contentType, :contentEncoding) = await retry(
        maxDelay: const Duration(seconds: 1),
        maxAttempts: 2,
        () => makeRequest(parsedImageUrl, deadline: deadline),
        retryIf: (e) =>
            DateTime.timestamp().isBefore(deadline) &&
            (e is SocketException ||
                e is HttpException ||
                e is ServerSideException),
      );

      return shelf.Response(
        statusCode,
        body: body,
        headers: {
          'Cache-control': 'max-age=3600, public',
          'content-type': ?contentType,
          'content-encoding': ?contentEncoding,
          ...securityHeaders,
        },
      );
    } on ProhibitedDestinationException catch (e) {
      return shelf.Response.badRequest(
        body: e.message,
        headers: securityHeaders,
      );
    } on TooLargeException {
      return shelf.Response.badRequest(
        body: 'Image too large',
        headers: securityHeaders,
      );
    } on RedirectException catch (e) {
      return shelf.Response.badRequest(
        body: e.message,
        headers: securityHeaders,
      );
    } on RequestTimeoutException catch (e) {
      return shelf.Response.badRequest(
        body: e.message,
        headers: securityHeaders,
      );
    } on ServerSideException catch (e) {
      return shelf.Response.badRequest(
        body: 'Failed to retrieve image. Status code ${e.statusCode}',
        headers: securityHeaders,
      );
    } on TlsException catch (e) {
      return shelf.Response.badRequest(
        body: 'Failed to retrieve image. TLS error: ${e.message}',
        headers: securityHeaders,
      );
    } on HttpException catch (e) {
      return shelf.Response.badRequest(
        body: 'Failed to retrieve image. ${e.message}',
        headers: securityHeaders,
      );
    } on DnsLookupException catch (e) {
      return shelf.Response.badRequest(
        body: 'Failed to retrieve image. ${e.message}',
        headers: securityHeaders,
      );
    } on SocketException catch (e) {
      return shelf.Response.badRequest(
        body: 'Failed to retrieve image. ${e.message}',
        headers: securityHeaders,
      );
    } on IOException {
      return shelf.Response.badRequest(
        body: 'Failed to retrieve image.',
        headers: securityHeaders,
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

class RedirectException implements Exception {
  String message;
  RedirectException(this.message);
}

final class ProhibitedDestinationException implements Exception {
  final String message;
  ProhibitedDestinationException(this.message);
}

final class DnsLookupException implements Exception {
  final String message;
  DnsLookupException(this.message);
}

class RequestTimeoutException implements Exception {
  String message;
  RequestTimeoutException(this.message);
}

Uint8List hmacSign(Uint8List key, Uint8List imageUrlBytes) {
  return Hmac(sha256, key).convert(imageUrlBytes).bytes as Uint8List;
}

/// Buffers all bytes from [stream] up to [maxBytes].
///
/// Throws a [TooLargeException] if [stream] emits more than [maxBytes] bytes.
/// Throws a [RequestTimeoutException] if [timeout] elapses before [stream]
/// completes, canceling the subscription immediately.
Future<Uint8List> readAllBytes(
  Stream<List<int>> stream,
  int maxBytes, {
  Duration? timeout,
}) async {
  // Use a single total Timer rather than Stream.timeout: Stream.timeout resets
  // on every chunk, so even with an in-loop deadline check a slow-drip body
  // that sends a byte right before the deadline and then stalls could hang for
  // nearly 2x the budget before timing out.
  final builder = BytesBuilder();
  final completer = Completer<Uint8List>();
  late final StreamSubscription<List<int>> subscription;
  Timer? timer;
  if (timeout != null) {
    timer = Timer(timeout, () {
      if (!completer.isCompleted) {
        completer.completeError(RequestTimeoutException('No response'));
        unawaited(subscription.cancel().catchError((_) {}));
      }
    });
  }
  subscription = stream.listen(
    (chunk) {
      if (builder.length + chunk.length > maxBytes) {
        timer?.cancel();
        if (!completer.isCompleted) {
          completer.completeError(TooLargeException());
        }
        unawaited(subscription.cancel().catchError((_) {}));
        return;
      }
      builder.add(chunk);
    },
    onError: (Object error, StackTrace stackTrace) {
      timer?.cancel();
      if (!completer.isCompleted) {
        completer.completeError(error, stackTrace);
      }
    },
    onDone: () {
      timer?.cancel();
      if (!completer.isCompleted) {
        completer.complete(builder.takeBytes());
      }
    },
    cancelOnError: true,
  );
  return await completer.future;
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
/// Throws a [DnsLookupException] when DNS resolution fails so broken domains
/// fail immediately without attempting a second lookup in [HttpClient.getUrl]
/// or retrying.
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
  final List<InternetAddress> addresses;
  try {
    addresses = await InternetAddress.lookup(host);
  } on SocketException catch (e) {
    throw DnsLookupException(e.message);
  }
  if (addresses.isEmpty) {
    return false;
  }
  for (final address in addresses) {
    if (isProhibitedAddress(address)) {
      if (isTesting && address.isLoopback) {
        // Allow loopback in unit tests
      } else {
        return false;
      }
    }
  }
  return true;
}
