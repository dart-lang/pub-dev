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

/// Function resolving a hostname to candidate [InternetAddress] values.
typedef HostLookup = Future<List<InternetAddress>> Function(String host);

/// Creates an [HttpClient] that resolves each target host once per TCP
/// connection via [lookup], rejects destinations with any address prohibited by
/// [isProhibitedAddress], and connects directly to the validated addresses.
///
/// When [allowLoopback] is `true`, `localhost` hostnames and canonical loopback
/// addresses (`127.0.0.0/8`, `::1`) are permitted for local tests.
HttpClient createHttpClient({
  HostLookup lookup = InternetAddress.lookup,
  bool? allowLoopback,
}) {
  final permitLoopback = allowLoopback ?? isTesting;
  final httpClient = HttpClient()
    ..autoUncompress = false
    ..connectionTimeout = const Duration(seconds: 5)
    ..idleTimeout = const Duration(seconds: 15);
  httpClient.findProxy = (_) => 'DIRECT';
  httpClient.connectionFactory = (uri, proxyHost, proxyPort) async {
    if (proxyHost != null || proxyPort != null) {
      throw ProhibitedDestinationException(
        'Proxied connections are not allowed',
      );
    }
    return _connectPinned(uri, lookup: lookup, allowLoopback: permitLoopback);
  };
  return httpClient;
}

// The client used for requesting the images.
// Using raw dart:io client such that we can disable autoUncompress and pin
// validated resolved addresses via connectionFactory.
final HttpClient client = createHttpClient();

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
      if (!_isAllowedDestinationUri(url, allowLoopback: isTesting)) {
        throw ProhibitedDestinationException(
          _prohibitedDestinationMessage(redirectCount),
        );
      }
      final connectTimeout = remainingTime();
      final requestFuture = client.getUrl(url);
      HttpClientRequest? upstreamRequest;
      HttpClientResponse? response;
      var responseListened = false;
      try {
        try {
          upstreamRequest = await requestFuture.timeout(
            connectTimeout,
            onTimeout: () {
              unawaited(requestFuture.then((r) => r.abort(), onError: (_) {}));
              throw RequestTimeoutException('No response');
            },
          );
        } on ProhibitedDestinationException {
          throw ProhibitedDestinationException(
            _prohibitedDestinationMessage(redirectCount),
          );
        }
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
          case final int statusCode && >= 400 && < 500:
            throw ClientSideException(statusCode: statusCode);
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
        headers: _responseHeaders(
          cacheControl: _successCacheControl,
          contentType: contentType,
          contentEncoding: contentEncoding,
        ),
      );
    } on ProhibitedDestinationException catch (e) {
      return shelf.Response.notFound(
        e.message,
        headers: _responseHeaders(cacheControl: _upstreamErrorCacheControl),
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
    } on DnsLookupException catch (e) {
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

String _prohibitedDestinationMessage(int redirectCount) => redirectCount == 0
    ? 'Prohibited proxied destination url'
    : 'Prohibited redirect destination url.';

/// Validates syntactic and hostname restrictions for a proxied [url]:
/// 1. Requires `http` or `https` with a non-empty authority, port in
///    `1..65535`, and no `%` or trailing dot in the hostname (e.g.
///    `img.shields.io.` or `metadata.google.internal.`). URL fragments (such as
///    `#gh-dark-mode-only`) are permitted.
/// 2. Rejects `metadata.google.internal`, `.internal`, `.local`, and
///    `169.254.169.254`.
/// 3. Rejects `localhost` and `.localhost` unless [allowLoopback] is `true`.
bool _isAllowedDestinationUri(Uri url, {required bool allowLoopback}) {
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
  if (!allowLoopback && (host == 'localhost' || host.endsWith('.localhost'))) {
    return false;
  }
  return true;
}

/// Resolves [url] via [lookup] (bypassing lookup for canonical IP literals) and
/// returns the list only if it is non-empty and every address is allowed.
///
/// Throws a [ProhibitedDestinationException] if the URI or any resolved address
/// is prohibited (or if lookup yields no addresses).
/// Throws a [DnsLookupException] when [lookup] throws a [SocketException].
Future<List<InternetAddress>> _resolveAllowedAddresses(
  Uri url, {
  required HostLookup lookup,
  required bool allowLoopback,
}) async {
  if (!_isAllowedDestinationUri(url, allowLoopback: allowLoopback)) {
    throw ProhibitedDestinationException('Prohibited destination url');
  }
  final host = url.host.toLowerCase();
  final literal = InternetAddress.tryParse(host);
  final List<InternetAddress> addresses;
  if (literal != null) {
    addresses = [literal];
  } else {
    try {
      addresses = await lookup(host);
    } on SocketException catch (e) {
      throw DnsLookupException(e.message);
    }
  }
  if (addresses.isEmpty) {
    throw ProhibitedDestinationException('Prohibited destination url');
  }
  for (final address in addresses) {
    if (isProhibitedAddress(address) &&
        !(allowLoopback && address.isLoopback)) {
      throw ProhibitedDestinationException('Prohibited destination url');
    }
  }
  return addresses;
}

/// Connects directly to the validated addresses resolved for [uri], wrapping
/// `https` connections with TLS verified against `uri.host` so SNI and
/// certificate hostname checks match the original request URI.
ConnectionTask<Socket> _connectPinned(
  Uri uri, {
  required HostLookup lookup,
  required bool allowLoopback,
}) {
  var cancelled = false;
  ConnectionTask<Socket>? activeTcpTask;
  Socket? activeSocket;

  void cancel() {
    cancelled = true;
    activeTcpTask?.cancel();
    activeSocket?.destroy();
  }

  Future<Socket> connect() async {
    final addresses = await _resolveAllowedAddresses(
      uri,
      lookup: lookup,
      allowLoopback: allowLoopback,
    );
    if (cancelled) {
      throw const SocketException('Connection attempt cancelled');
    }
    final isSecure = uri.isScheme('https');
    SocketException? lastError;
    StackTrace? lastStackTrace;
    for (final address in addresses) {
      if (cancelled) {
        throw const SocketException('Connection attempt cancelled');
      }
      try {
        final task = await Socket.startConnect(address, uri.port);
        if (cancelled) {
          task.cancel();
          unawaited(task.socket.then((s) => s.destroy(), onError: (_) {}));
          throw const SocketException('Connection attempt cancelled');
        }
        activeTcpTask = task;
        final socket = await task.socket;
        activeTcpTask = null;
        if (cancelled) {
          socket.destroy();
          throw const SocketException('Connection attempt cancelled');
        }
        if (!isSecure) {
          return socket;
        }
        activeSocket = socket;
        try {
          final secureSocket = await SecureSocket.secure(
            socket,
            host: uri.host,
          );
          activeSocket = null;
          if (cancelled) {
            secureSocket.destroy();
            throw const SocketException('Connection attempt cancelled');
          }
          return secureSocket;
        } catch (_) {
          activeSocket = null;
          socket.destroy();
          rethrow;
        }
      } on SocketException catch (e, st) {
        activeTcpTask = null;
        activeSocket = null;
        if (cancelled) rethrow;
        lastError = e;
        lastStackTrace = st;
      }
    }
    Error.throwWithStackTrace(lastError!, lastStackTrace!);
  }

  // dart:_http attaches its listener to ConnectionTask.socket in a `.then`
  // callback on the microtask after connectionFactory completes; mark a sibling
  // listener so synchronous/fast failures (such as rejected IP literals) are
  // not reported as uncaught zone errors during that handoff while still
  // propagating to HttpClient.getUrl.
  final socketFuture = connect()..ignore();
  return ConnectionTask.fromSocket(socketFuture, cancel);
}
