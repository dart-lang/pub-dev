// Copyright (c) 2025, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:async/async.dart';
import 'package:crypto/crypto.dart';
import 'package:pub_dev_image_proxy/image_proxy_service.dart';
import 'package:shelf/shelf.dart' as shelf;
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:test/test.dart';

Future<int> startImageProxy() async {
  final p = await Process.start(
    Platform.resolvedExecutable,
    ['run', '-r', 'bin/server.dart'],
    environment: {'IMAGE_PROXY_TESTING': 'true', 'IMAGE_PROXY_PORT': '0'},
  );
  final StringBuffer logBuffer = StringBuffer();
  addTearDown(() {
    p.kill();
    printOnFailure(logBuffer.toString());
  });
  int? port;
  final splitter = StreamSplitter(p.stdout);
  splitter.split().listen((data) {
    logBuffer.write(utf8.decode(data));
  });
  p.stderr.transform(utf8.decoder).listen((data) {
    logBuffer.write(data);
  });
  await for (final line in LineSplitter().bind(
    Utf8Decoder().bind(splitter.split()),
  )) {
    if (RegExp(r'Serving image proxy on port (\d+)\D').firstMatch(line)
        case final Match match) {
      port = int.parse(match[1]!);
      break;
    }
  }
  return port!;
}

Stream<List<int>> infiniteStream() async* {
  while (true) {
    yield List.generate(1000, (i) => 0);
  }
}

void validateSecurityHeaders(HttpClientResponse response) {
  for (final header in securityHeaders.entries) {
    expect(response.headers[header.key], [header.value]);
  }
}

Future<({int port, int Function() rateLimitCalls})>
startImageServerWithStats() async {
  var i = 0;
  var rateLimitCount = 0;
  final server = await shelf_io.serve(
    (shelf.Request request) async {
      switch (request.url.path) {
        case 'path/to/image.jpg':
          return shelf.Response.ok(
            File(jpgImagePath).readAsBytesSync(),
            headers: {'content-type': 'image/jpeg'},
          );
        case 'path/to/image.png':
          return shelf.Response.ok(
            File(pngImagePath).readAsBytesSync(),
            headers: {'content-type': 'image/png'},
          );
        case 'path/to/image.svg':
          return shelf.Response.ok(
            GZipCodec().encode(File(svgImagePath).readAsBytesSync()),
            headers: {
              'content-type': 'image/svg+xml',
              'Content-Encoding': 'gzip',
            },
          );
        case 'canBeCachedLong':
          return shelf.Response.ok(
            File(jpgImagePath).readAsBytesSync(),
            headers: {
              'content-type': 'image/jpeg',
              'cache-control': 'max-age=20000, public',
            },
          );
        case 'redirect':
          return shelf.Response.movedPermanently('path/to/image.jpg');
        case 'redir/step1':
          return shelf.Response.movedPermanently('/other/step2');
        case 'other/step2':
          return shelf.Response.movedPermanently('final.jpg');
        case 'other/final.jpg':
          return shelf.Response.ok(
            File(jpgImagePath).readAsBytesSync(),
            headers: {'content-type': 'image/jpeg'},
          );
        case 'redirectForever':
          return shelf.Response.movedPermanently('redirectForever');
        case 'badRedirectLocation':
          return shelf.Response(
            HttpStatus.found,
            headers: {'location': 'http://[::1'},
          );
        case 'badPortRedirect':
          return shelf.Response(
            HttpStatus.found,
            headers: {'location': 'http://localhost:99999/img.png'},
          );
        case 'prohibitedRedirect':
          return shelf.Response(
            HttpStatus.found,
            headers: {'location': 'http://[::ffff:169.254.169.254]/img.png'},
          );
        case 'serverError':
          return shelf.Response.internalServerError();
        case 'worksSecondTime':
          if (i++ == 0) {
            return shelf.Response.internalServerError();
          }
          return shelf.Response.ok(
            File(jpgImagePath).readAsBytesSync(),
            headers: {'content-type': 'image/jpeg'},
          );
        case 'rateLimited':
          rateLimitCount++;
          return shelf.Response(
            HttpStatus.tooManyRequests,
            body: 'Rate limit exceeded',
          );
        case 'forbidden':
          return shelf.Response.forbidden('Forbidden');
        case 'timeout':
          await Future.delayed(Duration(hours: 1));
          return shelf.Response.notFound('Not found');
        case 'timeoutstreaming':
          late final StreamController lateStreamController;
          lateStreamController = StreamController(
            onListen: () async {
              // Return a single byte, and then stall.
              lateStreamController.add([1]);
              await Future.delayed(Duration(hours: 1));
              await lateStreamController.close();
            },
          );
          return shelf.Response.ok(
            lateStreamController.stream,
            headers: {'content-type': 'image/jpeg'},
          );
        case 'okstreaming':
          return shelf.Response.ok(
            // Has no content-length
            File(jpgImagePath).openRead(),
            headers: {'content-type': 'image/jpeg'},
          );
        case 'toobig':
          return shelf.Response.ok(
            infiniteStream(),
            headers: {
              'content-type': 'image/jpeg',
              'content-length': '100000000',
            },
          );
        case 'toobigstreaming':
          return shelf.Response.ok(
            infiniteStream(),
            headers: {'content-type': 'image/jpeg'},
          );
        default:
          return shelf.Response.notFound('Not found');
      }
    },
    InternetAddress.loopbackIPv4,
    0,
  );
  addTearDown(() => server.close(force: true));
  return (port: server.port, rateLimitCalls: () => rateLimitCount);
}

Future<int> startImageServer() async =>
    (await startImageServerWithStats()).port;

final jpgImagePath = 'test/test_data/image.jpg';
final pngImagePath = 'test/test_data/image.png';
final svgImagePath = 'test/test_data/image.svg';

final now = DateTime.timestamp();
final yesterday = DateTime.utc(now.year, now.month, now.day - 1);
final today = DateTime.utc(now.year, now.month, now.day);
final tomorrow = DateTime.utc(now.year, now.month, now.day + 1);

Future<HttpClientResponse> getImage({
  required int imageProxyPort,
  required Uri imageUrl,
  DateTime? day,
  bool disturbSignature = false,
}) async {
  final client = HttpClient();
  addTearDown(() => client.close(force: true));
  day ??= today;
  final dailySecret = await getDailySecretMock(day.millisecondsSinceEpoch);
  final signature = hmacSign(dailySecret, utf8.encode(imageUrl.toString()));
  if (disturbSignature) {
    signature[0]++;
  }
  final url = Uri(
    scheme: 'http',
    host: 'localhost',
    port: imageProxyPort,
    pathSegments: [
      base64Encode(signature),
      day.millisecondsSinceEpoch.toString(),
      imageUrl.toString(),
    ],
  );
  final request = await client.getUrl(url);
  return await request.close();
}

Future<void> main() async {
  test('Can proxy images (GET and HEAD, 405 no-store on POST)', () async {
    final imageProxyPort = await startImageProxy();
    final imageServerPort = await startImageServer();

    for (final day in [yesterday, today, tomorrow]) {
      final response = await getImage(
        day: day,
        imageProxyPort: imageProxyPort,
        imageUrl: Uri.parse(
          'http://localhost:$imageServerPort/path/to/image.jpg',
        ),
      );
      validateSecurityHeaders(response);
      expect(response.statusCode, 200);
      expect(response.headers['content-type']!.single, 'image/jpeg');
      expect(
        response.headers['cache-control']!.single,
        'public, max-age=3600, stale-while-revalidate=300',
      );
      final hash = await sha256.bind(response).single;
      final expected = sha256.convert(File(jpgImagePath).readAsBytesSync());
      expect(hash, expected);
    }

    {
      final response = await getImage(
        day: today,
        imageProxyPort: imageProxyPort,
        imageUrl: Uri.parse(
          'http://localhost:$imageServerPort/path/to/image.png',
        ),
      );
      validateSecurityHeaders(response);
      expect(response.statusCode, 200);
      expect(response.headers['content-type']!.single, 'image/png');
      final hash = await sha256.bind(response).single;
      final expected = sha256.convert(File(pngImagePath).readAsBytesSync());
      expect(hash, expected);
    }

    {
      final response = await getImage(
        day: today,
        imageProxyPort: imageProxyPort,
        imageUrl: Uri.parse(
          'http://localhost:$imageServerPort/path/to/image.svg',
        ),
      );
      validateSecurityHeaders(response);
      expect(response.statusCode, 200);
      expect(response.headers['content-type']!.single, 'image/svg+xml');
      final hash = await sha256.bind(response).single;
      final expected = sha256.convert(File(svgImagePath).readAsBytesSync());
      expect(hash, expected);
    }

    {
      final response = await getImage(
        day: today,
        imageProxyPort: imageProxyPort,
        imageUrl: Uri.parse('http://localhost:$imageServerPort/okstreaming'),
      );
      validateSecurityHeaders(response);
      expect(response.statusCode, 200);
      expect(response.headers['content-type']!.single, 'image/jpeg');
      final jpgFile = File(jpgImagePath).readAsBytesSync();
      expect(response.contentLength, jpgFile.length);
      final hash = await sha256.bind(response).single;
      final expected = sha256.convert(jpgFile);
      expect(hash, expected);
    }

    {
      final imageUrl = 'http://localhost:$imageServerPort/path/to/image.png';
      final dailySecret = await getDailySecretMock(
        today.millisecondsSinceEpoch,
      );
      final signature = hmacSign(dailySecret, utf8.encode(imageUrl));
      final proxyUri = Uri(
        scheme: 'http',
        host: 'localhost',
        port: imageProxyPort,
        pathSegments: [
          base64Encode(signature),
          today.millisecondsSinceEpoch.toString(),
          imageUrl,
        ],
      );
      final httpClient = HttpClient();
      addTearDown(() => httpClient.close(force: true));

      final headRequest = await httpClient.openUrl('HEAD', proxyUri);
      final headResponse = await headRequest.close();
      final headBytes = await headResponse.fold<List<int>>(
        <int>[],
        (prev, chunk) => prev..addAll(chunk),
      );
      validateSecurityHeaders(headResponse);
      expect(headResponse.statusCode, 200);
      expect(headBytes, isEmpty);

      final postRequest = await httpClient.openUrl('POST', proxyUri);
      final postResponse = await postRequest.close();
      await postResponse.drain<void>();
      validateSecurityHeaders(postResponse);
      expect(postResponse.statusCode, 405);
      expect(postResponse.headers['allow']!.single, 'GET, HEAD');
      expect(postResponse.headers['cache-control']!.single, 'no-store');
    }
  });

  test(
    'Returns cacheable 410 Gone on past dates and uncached 400 on future dates',
    () async {
      final imageProxyPort = await startImageProxy();
      final imageServerPort = await startImageServer();
      {
        final response = await getImage(
          imageProxyPort: imageProxyPort,
          imageUrl: Uri.parse(
            'http://localhost:$imageServerPort/path/to/image.jpg',
          ),
          day: yesterday.subtract(const Duration(days: 1)),
        );
        validateSecurityHeaders(response);
        expect(response.statusCode, 410);
        expect(
          response.headers['cache-control']!.single,
          'public, max-age=86400',
        );
        expect(
          await Utf8Codec().decodeStream(response),
          'malformed request, proxy url expired',
        );
      }
      {
        final response = await getImage(
          imageProxyPort: imageProxyPort,
          imageUrl: Uri.parse(
            'http://localhost:$imageServerPort/path/to/image.jpg',
          ),
          day: tomorrow.add(Duration(days: 1)),
        );
        validateSecurityHeaders(response);
        expect(response.statusCode, 400);
        expect(response.headers['cache-control']!.single, 'no-store');
        expect(
          await Utf8Codec().decodeStream(response),
          'malformed request, proxy url expired',
        );
      }
    },
  );

  test('Returns cacheable 404 on malformed paths and robots.txt', () async {
    final imageProxyPort = await startImageProxy();
    final httpClient = HttpClient();
    addTearDown(() => httpClient.close(force: true));

    for (final path in [
      '/',
      '/robots.txt',
      '/sig/part2/${today.millisecondsSinceEpoch}/https://example.com/a.png',
    ]) {
      final request = await httpClient.getUrl(
        Uri.parse('http://localhost:$imageProxyPort$path'),
      );
      final response = await request.close();
      await response.drain<void>();
      validateSecurityHeaders(response);
      expect(response.statusCode, 404, reason: 'path=$path');
      expect(
        response.headers['cache-control']!.single,
        'public, max-age=3600',
        reason: 'path=$path',
      );
    }
  });

  test('Fails with bad hmac', () async {
    final imageProxyPort = await startImageProxy();
    final imageServerPort = await startImageServer();
    {
      final response = await getImage(
        imageProxyPort: imageProxyPort,
        imageUrl: Uri.parse(
          'http://localhost:$imageServerPort/path/to/image.jpg',
        ),
        day: today,
        disturbSignature: true,
      );
      validateSecurityHeaders(response);
      expect(response.statusCode, 401);

      expect(await Utf8Codec().decodeStream(response), 'Bad hmac');
    }
  });

  test('Fails with too long query url', () async {
    final imageProxyPort = await startImageProxy();
    final imageServerPort = await startImageServer();
    {
      final response = await getImage(
        imageProxyPort: imageProxyPort,
        imageUrl: Uri.parse(
          'http://localhost:$imageServerPort/next/' * 1000 + 'image.jpg',
        ),
        day: today,
        disturbSignature: true,
      );
      validateSecurityHeaders(response);
      expect(response.statusCode, 404);
      expect(response.headers['cache-control']!.single, 'public, max-age=3600');

      expect(await Utf8Codec().decodeStream(response), 'proxied url too long');
    }
  });

  test('Follows redirect', () async {
    final imageProxyPort = await startImageProxy();
    final imageServerPort = await startImageServer();
    {
      final response = await getImage(
        imageProxyPort: imageProxyPort,
        imageUrl: Uri.parse('http://localhost:$imageServerPort/redirect'),
        day: today,
      );
      validateSecurityHeaders(response);

      expect(response.statusCode, 200);
      final hash = await sha256.bind(response).single;
      final expected = sha256.convert(File(jpgImagePath).readAsBytesSync());
      expect(hash, expected);
    }
  });

  test('Follows multi-step relative redirect across paths', () async {
    final imageProxyPort = await startImageProxy();
    final imageServerPort = await startImageServer();
    {
      final response = await getImage(
        imageProxyPort: imageProxyPort,
        imageUrl: Uri.parse('http://localhost:$imageServerPort/redir/step1'),
        day: today,
      );
      validateSecurityHeaders(response);

      expect(response.statusCode, 200);
      final hash = await sha256.bind(response).single;
      final expected = sha256.convert(File(jpgImagePath).readAsBytesSync());
      expect(hash, expected);
    }
  });

  test('Fails with infinite redirect', () async {
    final imageProxyPort = await startImageProxy();
    final imageServerPort = await startImageServer();
    {
      final response = await getImage(
        imageProxyPort: imageProxyPort,
        imageUrl: Uri.parse(
          'http://localhost:$imageServerPort/redirectForever',
        ),
        day: today,
      );
      validateSecurityHeaders(response);

      expect(await Utf8Codec().decodeStream(response), 'Too many redirects.');
      expect(response.statusCode, 404);
      expect(response.headers['cache-control']!.single, 'public, max-age=300');
    }
  });

  test('Fails with 500', () async {
    final imageProxyPort = await startImageProxy();
    final imageServerPort = await startImageServer();
    {
      final response = await getImage(
        imageProxyPort: imageProxyPort,
        imageUrl: Uri.parse('http://localhost:$imageServerPort/serverError'),
        day: today,
      );
      validateSecurityHeaders(response);

      expect(
        await Utf8Codec().decodeStream(response),
        'Failed to retrieve image. Status code 500',
      );
      expect(response.statusCode, 404);
      expect(response.headers['cache-control']!.single, 'public, max-age=300');
    }
  });

  test(
    'Maps upstream 4xx (404, 403, 429) to cacheable 404 without retrying',
    () async {
      final imageProxyPort = await startImageProxy();
      final (:port, :rateLimitCalls) = await startImageServerWithStats();
      final imageServerPort = port;
      {
        final response = await getImage(
          imageProxyPort: imageProxyPort,
          imageUrl: Uri.parse('http://localhost:$imageServerPort/doesntexist'),
          day: today,
        );
        validateSecurityHeaders(response);

        expect(
          await Utf8Codec().decodeStream(response),
          'Failed to retrieve image. Status code 404',
        );
        expect(response.statusCode, 404);
        expect(
          response.headers['cache-control']!.single,
          'public, max-age=300',
        );
      }
      {
        final response = await getImage(
          imageProxyPort: imageProxyPort,
          imageUrl: Uri.parse('http://localhost:$imageServerPort/rateLimited'),
          day: today,
        );
        validateSecurityHeaders(response);

        expect(
          await Utf8Codec().decodeStream(response),
          'Failed to retrieve image. Status code 429',
        );
        expect(response.statusCode, 404);
        expect(
          response.headers['cache-control']!.single,
          'public, max-age=300',
        );
        expect(rateLimitCalls(), 1);
      }
      {
        final response = await getImage(
          imageProxyPort: imageProxyPort,
          imageUrl: Uri.parse('http://localhost:$imageServerPort/forbidden'),
          day: today,
        );
        validateSecurityHeaders(response);

        expect(
          await Utf8Codec().decodeStream(response),
          'Failed to retrieve image. Status code 403',
        );
        expect(response.statusCode, 404);
        expect(
          response.headers['cache-control']!.single,
          'public, max-age=300',
        );
      }
    },
  );

  test('Fails on bad dns', () async {
    final imageProxyPort = await startImageProxy();
    {
      final response = await getImage(
        imageProxyPort: imageProxyPort,
        imageUrl: Uri.parse('http://az743702.vo.msecnd.net/path/to/image.jpg'),
        day: today,
      );

      expect(
        await Utf8Codec().decodeStream(response),
        'Failed to retrieve image. Failed host lookup: \'az743702.vo.msecnd.net\'',
      );
      validateSecurityHeaders(response);
      expect(response.statusCode, 404);
      expect(response.headers['cache-control']!.single, 'public, max-age=300');
    }
  });

  test('Retries 500', () async {
    final imageProxyPort = await startImageProxy();
    final imageServerPort = await startImageServer();
    {
      final response = await getImage(
        imageProxyPort: imageProxyPort,
        imageUrl: Uri.parse(
          'http://localhost:$imageServerPort/worksSecondTime',
        ),
        day: today,
      );
      validateSecurityHeaders(response);

      expect(response.statusCode, 200);
      final hash = await sha256.bind(response).single;
      final expected = sha256.convert(File(jpgImagePath).readAsBytesSync());
      expect(hash, expected);
    }
  });

  test('Doesn\'t forward cache header', () async {
    final imageProxyPort = await startImageProxy();
    final imageServerPort = await startImageServer();
    {
      final response = await getImage(
        imageProxyPort: imageProxyPort,
        imageUrl: Uri.parse(
          'http://localhost:$imageServerPort/canBeCachedLong',
        ),
        day: today,
      );
      validateSecurityHeaders(response);

      expect(response.statusCode, 200);
      expect(
        response.headers['cache-control']!.single,
        'public, max-age=3600, stale-while-revalidate=300',
      );
      final hash = await sha256.bind(response).single;
      final expected = sha256.convert(File(jpgImagePath).readAsBytesSync());
      expect(hash, expected);
    }
  });

  test('times out', () async {
    final imageProxyPort = await startImageProxy();
    final imageServerPort = await startImageServer();
    {
      final response = await getImage(
        imageProxyPort: imageProxyPort,
        imageUrl: Uri.parse('http://localhost:$imageServerPort/timeout'),
        day: today,
      );
      validateSecurityHeaders(response);

      expect(response.statusCode, 404);
      expect(response.headers['cache-control']!.single, 'public, max-age=300');
      expect(await Utf8Codec().decodeStream(response), 'No response');
    }
    {
      final response = await getImage(
        imageProxyPort: imageProxyPort,
        imageUrl: Uri.parse(
          'http://localhost:$imageServerPort/timeoutstreaming',
        ),
        day: today,
      );
      validateSecurityHeaders(response);

      expect(response.statusCode, 404);
      expect(response.headers['cache-control']!.single, 'public, max-age=300');
      expect(await Utf8Codec().decodeStream(response), 'No response');
    }
    {
      // Stalled TLS handshake after TCP connect must also be bounded by
      // timeoutDelay rather than hanging until Cloud Run's request timeout.
      final stallServer = await ServerSocket.bind(
        InternetAddress.loopbackIPv4,
        0,
      );
      final stalledSockets = <Socket>[];
      addTearDown(() async {
        for (final s in stalledSockets) {
          s.destroy();
        }
        await stallServer.close();
      });
      stallServer.listen(stalledSockets.add);

      final response = await getImage(
        imageProxyPort: imageProxyPort,
        imageUrl: Uri.parse('https://127.0.0.1:${stallServer.port}/badge.svg'),
        day: today,
      );
      validateSecurityHeaders(response);
      expect(response.statusCode, 404);
      expect(response.headers['cache-control']!.single, 'public, max-age=300');
      expect(await Utf8Codec().decodeStream(response), 'No response');
    }
    {
      // Mid-body timeout must cancel the upstream response subscription so the
      // origin TCP socket is closed immediately rather than left open.
      final bodyStallServer = await ServerSocket.bind(
        InternetAddress.loopbackIPv4,
        0,
      );
      final clientDisconnected = Completer<void>();
      final serverSockets = <Socket>[];
      addTearDown(() async {
        for (final s in serverSockets) {
          s.destroy();
        }
        await bodyStallServer.close();
      });
      bodyStallServer.listen((socket) {
        serverSockets.add(socket);
        var sentPartialBody = false;
        socket.listen(
          (_) {
            if (!sentPartialBody) {
              sentPartialBody = true;
              socket.add(
                ascii.encode(
                  'HTTP/1.1 200 OK\r\n'
                  'Content-Type: image/jpeg\r\n'
                  'Content-Length: 100\r\n'
                  '\r\n'
                  'x',
                ),
              );
            }
          },
          onDone: () {
            if (!clientDisconnected.isCompleted) {
              clientDisconnected.complete();
            }
          },
          onError: (_) {
            if (!clientDisconnected.isCompleted) {
              clientDisconnected.complete();
            }
          },
        );
      });

      final response = await getImage(
        imageProxyPort: imageProxyPort,
        imageUrl: Uri.parse(
          'http://127.0.0.1:${bodyStallServer.port}/partial.jpg',
        ),
        day: today,
      );
      validateSecurityHeaders(response);
      expect(response.statusCode, 404);
      expect(response.headers['cache-control']!.single, 'public, max-age=300');
      expect(await Utf8Codec().decodeStream(response), 'No response');
      await clientDisconnected.future.timeout(const Duration(seconds: 2));
    }
  });

  test('protects against too big files', () async {
    final imageProxyPort = await startImageProxy();
    final imageServerPort = await startImageServer();
    {
      final response = await getImage(
        imageProxyPort: imageProxyPort,
        imageUrl: Uri.parse('http://localhost:$imageServerPort/toobig'),
        day: today,
      );
      validateSecurityHeaders(response);

      expect(response.statusCode, 404);
      expect(response.headers['cache-control']!.single, 'public, max-age=300');
      expect(await Utf8Codec().decodeStream(response), 'Image too large');
    }
    {
      final response = await getImage(
        imageProxyPort: imageProxyPort,
        imageUrl: Uri.parse(
          'http://localhost:$imageServerPort/toobigstreaming',
        ),
        day: today,
      );
      validateSecurityHeaders(response);

      expect(response.statusCode, 404);
      expect(response.headers['cache-control']!.single, 'public, max-age=300');
      expect(await Utf8Codec().decodeStream(response), 'Image too large');
    }
    {
      final response = await getImage(
        imageProxyPort: imageProxyPort,
        imageUrl: Uri.parse('http://metadata.google.internal/?vv=1'),
        day: today,
      );
      validateSecurityHeaders(response);
      expect(response.statusCode, 404);
      expect(response.headers['cache-control']!.single, 'public, max-age=300');
      expect(
        await Utf8Codec().decodeStream(response),
        'Prohibited proxied destination url',
      );
    }
  });

  test('Allows URLs with fragments (e.g. #gh-dark-mode-only)', () async {
    final imageProxyPort = await startImageProxy();
    final imageServerPort = await startImageServer();
    final response = await getImage(
      day: today,
      imageProxyPort: imageProxyPort,
      imageUrl: Uri.parse(
        'http://localhost:$imageServerPort/path/to/image.png#gh-dark-mode-only',
      ),
    );
    validateSecurityHeaders(response);
    expect(response.statusCode, 200);
    final hash = await sha256.bind(response).single;
    final expected = sha256.convert(File(pngImagePath).readAsBytesSync());
    expect(hash, expected);
  });

  test(
    'Handles TLS handshake errors, socket resets, and malformed authorities with cacheable 404 instead of 500',
    () async {
      final imageProxyPort = await startImageProxy();
      final imageServerPort = await startImageServer();

      final resetServer = await ServerSocket.bind(
        InternetAddress.loopbackIPv4,
        0,
      );
      addTearDown(resetServer.close);
      resetServer.listen((socket) {
        socket.destroy();
      });

      Future<HttpClientResponse> getRawImageUrl(String rawUrl) async {
        final client = HttpClient();
        addTearDown(() => client.close(force: true));
        final dailySecret = await getDailySecretMock(
          today.millisecondsSinceEpoch,
        );
        final signature = hmacSign(dailySecret, utf8.encode(rawUrl));
        final url = Uri(
          scheme: 'http',
          host: 'localhost',
          port: imageProxyPort,
          pathSegments: [
            base64Encode(signature),
            today.millisecondsSinceEpoch.toString(),
            rawUrl,
          ],
        );
        final request = await client.getUrl(url);
        return await request.close();
      }

      for (final badUrl in [
        'https://localhost:$imageServerPort/path/to/image.jpg',
        'https://localhost:${resetServer.port}/badge.svg',
        'http://localhost:${resetServer.port}/badge.svg',
        'http://localhost:$imageServerPort/badRedirectLocation',
        'http://localhost:$imageServerPort/badPortRedirect',
        'https://img.shields.io./badge/dart-3.0-blue.svg',
        'http://metadata.google.internal./computeMetadata/v1/',
        'https:///user-images.githubusercontent.com/123/demo.gif',
        'https://%20img.shields.io/badge/test.svg',
        'https://github.%0Acom/user/repo/raw/main/logo.png',
        'http://localhost:99999/x.png',
        'http://localhost:0/x.png',
      ]) {
        final response = await getRawImageUrl(badUrl);
        await response.drain<void>();
        validateSecurityHeaders(response);
        expect(response.statusCode, 404, reason: 'badUrl=$badUrl');
        expect(
          response.headers['cache-control']!.single,
          'public, max-age=300',
          reason: 'badUrl=$badUrl',
        );
      }
    },
  );

  test(
    'Rejects IPv4-mapped and non-global IPv6 destinations and redirects',
    () async {
      final imageProxyPort = await startImageProxy();
      final imageServerPort = await startImageServer();

      for (final rawUrl in [
        'http://[::ffff:169.254.169.254]/',
        'http://[::ffff:a9fe:a9fe]/',
        'http://[::ffff:127.0.0.1]:$imageServerPort/path/to/image.jpg',
        'http://[::]/',
        'http://[::169.254.169.254]/',
        'http://[::ffff:0:169.254.169.254]/',
        'http://[64:ff9b::169.254.169.254]/',
        'http://[2002:a9fe:a9fe::]/',
      ]) {
        final response = await getImage(
          imageProxyPort: imageProxyPort,
          imageUrl: Uri.parse(rawUrl),
          day: today,
        );
        validateSecurityHeaders(response);
        expect(response.statusCode, 404, reason: 'rawUrl=$rawUrl');
        expect(
          response.headers['cache-control']!.single,
          'public, max-age=300',
          reason: 'rawUrl=$rawUrl',
        );
        expect(
          await utf8.decodeStream(response),
          'Prohibited proxied destination url',
          reason: 'rawUrl=$rawUrl',
        );
      }

      final redirectResponse = await getImage(
        imageProxyPort: imageProxyPort,
        imageUrl: Uri.parse(
          'http://localhost:$imageServerPort/prohibitedRedirect',
        ),
        day: today,
      );
      validateSecurityHeaders(redirectResponse);
      expect(redirectResponse.statusCode, 404);
      expect(
        redirectResponse.headers['cache-control']!.single,
        'public, max-age=300',
      );
      expect(
        await utf8.decodeStream(redirectResponse),
        'Prohibited redirect destination url.',
      );
    },
  );

  group('createHttpClient pinned DNS resolution', () {
    test(
      'resolves once per connection, preserves Host header, and re-validates new connections',
      () async {
        String? receivedHost;
        var connectionCount = 0;
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => server.close(force: true));
        server.listen((request) async {
          connectionCount++;
          receivedHost = request.headers.value(HttpHeaders.hostHeader);
          request.response.persistentConnection = false;
          request.response.write('ok');
          await request.response.close();
        });

        var lookupCount = 0;
        final pinnedClient = createHttpClient(
          allowLoopback: true,
          lookup: (host) async {
            lookupCount++;
            expect(host, 'example.test');
            if (lookupCount == 1) {
              return [InternetAddress.loopbackIPv4];
            }
            return [InternetAddress('169.254.169.254')];
          },
        );
        addTearDown(() => pinnedClient.close(force: true));

        final uri = Uri.parse('http://example.test:${server.port}/image.png');
        final request = await pinnedClient.getUrl(uri);
        final response = await request.close();
        expect(await utf8.decodeStream(response), 'ok');
        expect(lookupCount, 1);
        expect(connectionCount, 1);
        expect(receivedHost, 'example.test:${server.port}');

        await expectLater(
          pinnedClient.getUrl(uri),
          throwsA(isA<ProhibitedDestinationException>()),
        );
        expect(lookupCount, 2);
        expect(connectionCount, 1);
      },
    );

    test(
      'rejects mixed allowed and prohibited lookup results without connecting',
      () async {
        var connected = false;
        final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(server.close);
        server.listen((socket) {
          connected = true;
          socket.destroy();
        });

        final pinnedClient = createHttpClient(
          allowLoopback: true,
          lookup: (_) async => [
            InternetAddress.loopbackIPv4,
            InternetAddress('169.254.169.254'),
          ],
        );
        addTearDown(() => pinnedClient.close(force: true));

        await expectLater(
          pinnedClient.getUrl(
            Uri.parse('http://example.test:${server.port}/image.png'),
          ),
          throwsA(isA<ProhibitedDestinationException>()),
        );
        expect(connected, isFalse);
      },
    );

    test(
      'rejects empty lookup, loopback when disallowed, and maps lookup failure to DnsLookupException',
      () async {
        final emptyClient = createHttpClient(
          allowLoopback: true,
          lookup: (_) async => const [],
        );
        addTearDown(() => emptyClient.close(force: true));
        await expectLater(
          emptyClient.getUrl(Uri.parse('http://example.test/image.png')),
          throwsA(isA<ProhibitedDestinationException>()),
        );

        final noLoopbackClient = createHttpClient(
          allowLoopback: false,
          lookup: (_) async => [InternetAddress.loopbackIPv4],
        );
        addTearDown(() => noLoopbackClient.close(force: true));
        await expectLater(
          noLoopbackClient.getUrl(Uri.parse('http://example.test/image.png')),
          throwsA(isA<ProhibitedDestinationException>()),
        );

        final failingDnsClient = createHttpClient(
          allowLoopback: true,
          lookup: (host) async =>
              throw SocketException("Failed host lookup: '$host'"),
        );
        addTearDown(() => failingDnsClient.close(force: true));
        await expectLater(
          failingDnsClient.getUrl(Uri.parse('http://missing.test/image.png')),
          throwsA(isA<DnsLookupException>()),
        );
      },
    );

    test(
      'falls back to next validated address on SocketException without re-resolving',
      () async {
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => server.close(force: true));
        server.listen((request) async {
          request.response.write('ok');
          await request.response.close();
        });

        var lookupCount = 0;
        final pinnedClient = createHttpClient(
          allowLoopback: true,
          lookup: (_) async {
            lookupCount++;
            return [InternetAddress.loopbackIPv6, InternetAddress.loopbackIPv4];
          },
        );
        addTearDown(() => pinnedClient.close(force: true));

        final request = await pinnedClient.getUrl(
          Uri.parse('http://dualstack.test:${server.port}/image.png'),
        );
        final response = await request.close();
        expect(await utf8.decodeStream(response), 'ok');
        expect(lookupCount, 1);
      },
    );

    test(
      'preserves original hostname in TLS SNI when dialing a pinned address',
      () async {
        final clientHello = Completer<List<int>>();
        final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(server.close);
        server.listen((socket) {
          socket.listen((chunk) {
            if (!clientHello.isCompleted) {
              clientHello.complete(chunk);
            }
            socket.destroy();
          }, onError: (_) {});
        });

        final pinnedClient = createHttpClient(
          allowLoopback: true,
          lookup: (_) async => [InternetAddress.loopbackIPv4],
        );
        addTearDown(() => pinnedClient.close(force: true));

        await expectLater(
          pinnedClient.getUrl(
            Uri.parse('https://sni-check.example:${server.port}/image.png'),
          ),
          throwsA(isA<IOException>()),
        );
        final bytes = await clientHello.future.timeout(
          const Duration(seconds: 2),
        );
        expect(latin1.decode(bytes), contains('sni-check.example'));
      },
    );
  });
}
