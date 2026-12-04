// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:pub_integration/src/fake_pub_server_process.dart';
import 'package:test/test.dart';

void main() {
  group('FakePubServerProcess', () {
    test(
      'binds distinct ephemeral ports for multiple running instances',
      () async {
        final server1 = await FakePubServerProcess.start();
        FakePubServerProcess? server2;
        try {
          await server1.started;
          server2 = await FakePubServerProcess.start();
          await server2.started;

          final ports = {
            server1.port,
            server1.storagePort,
            server2.port,
            server2.storagePort,
          };
          expect(ports, hasLength(4));
          for (final port in ports) {
            expect(port, greaterThan(0));
          }

          final rs1 = await http.get(
            Uri.parse('http://localhost:${server1.port}/'),
          );
          final rs2 = await http.get(
            Uri.parse('http://localhost:${server2.port}/'),
          );
          expect(rs1.statusCode, 200);
          expect(rs2.statusCode, 200);
        } finally {
          await Future.wait([
            if (server2 != null) server2.kill(),
            server1.kill(),
          ]);
        }
      },
      timeout: Timeout.factor(testTimeoutFactor),
    );

    test(
      'exits without printing ready line when a port is already bound',
      () async {
        final busyServer = await HttpServer.bind(
          InternetAddress.loopbackIPv4,
          0,
        );
        try {
          final appDir = p.join(Directory.current.path, '../../app');
          final pr = await Process.run('dart', [
            '--enable-asserts',
            'bin/fake_server.dart',
            'run',
            '--port=0',
            '--storage-port=0',
            '--search-port=0',
            '--analyzer-port=${busyServer.port}',
          ], workingDirectory: appDir);

          expect(pr.exitCode, isNot(0));
          expect(pr.stderr.toString(), contains('SocketException'));
          expect(
            pr.stdout.toString(),
            isNot(
              matches(
                RegExp(r'^running on port \d+ \(storage:', multiLine: true),
              ),
            ),
          );
        } finally {
          await busyServer.close();
        }
      },
      timeout: Timeout.factor(testTimeoutFactor),
    );
  });
}
