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

Future<int> startImageServer() async {
  var i = 0;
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
    'localhost',
    0,
  );
  return server.port;
}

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
  test('Can proxy images', () async {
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
      expect(response.headers['cache-control']!.single, 'max-age=3600, public');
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
  });

  test('Fails on days outside recent range', () async {
    final imageProxyPort = await startImageProxy();
    final imageServerPort = await startImageServer();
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

      expect(
        await Utf8Codec().decodeStream(response),
        'malformed request, proxy url expired',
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
      expect(response.statusCode, 400);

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
      expect(response.statusCode, 400);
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
      expect(response.statusCode, 400);
    }
  });

  test('Fails on 4xx', () async {
    final imageProxyPort = await startImageProxy();
    final imageServerPort = await startImageServer();
    {
      final response = await getImage(
        imageProxyPort: imageProxyPort,
        imageUrl: Uri.parse('http://localhost:$imageServerPort/doesntexist'),
        day: today,
      );
      validateSecurityHeaders(response);

      expect(await Utf8Codec().decodeStream(response), 'Not found');
      expect(response.statusCode, 404);
    }
  });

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
      expect(response.statusCode, 400);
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
      // The proxy doesn't cache as long time as the original.
      expect(response.headers['cache-control']!.single, 'max-age=3600, public');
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

      expect(response.statusCode, 400);
      // The proxy doesn't cache as long time as the original.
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

      expect(response.statusCode, 400);
      // The proxy doesn't cache as long time as the original.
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
      expect(response.statusCode, 400);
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
      expect(response.statusCode, 400);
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

      expect(response.statusCode, 400);
      // The proxy doesn't cache as long time as the original.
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

      expect(response.statusCode, 400);
      // The proxy doesn't cache as long time as the original.
      expect(await Utf8Codec().decodeStream(response), 'Image too large');
    }
    {
      final response = await getImage(
        imageProxyPort: imageProxyPort,
        imageUrl: Uri.parse('http://metadata.google.internal/?vv=1'),
        day: today,
      );
      validateSecurityHeaders(response);
      expect(response.statusCode, 400);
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
    'Handles TLS handshake errors, socket resets, and malformed authorities with 400 instead of 500',
    () async {
      final imageProxyPort = await startImageProxy();
      final imageServerPort = await startImageServer();

      final resetServer = await ServerSocket.bind('localhost', 0);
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
        expect(response.statusCode, 400, reason: 'badUrl=$badUrl');
      }
    },
  );
}
