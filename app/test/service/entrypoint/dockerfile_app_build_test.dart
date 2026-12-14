// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

@Tags(['presubmit-only'])
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:_pub_shared/worker/docker_utils.dart';
import 'package:path/path.dart' as p;
import 'package:pub_dev/shared/utils.dart';
import 'package:test/test.dart';

import '../openid/crypto_test_utils.dart';

void main() {
  test('building Dockerfile.app', () async {
    await buildAppDockerImage();

    // Verify the bundled signature_verifier binary and its native library run
    // inside the minimal FROM scratch image.
    await withTempDirectory((dir) async {
      const inputText = 'dockerfile-signature-check';
      final pair = await generateRsaKeyPair();
      final validSig = await signTextWithRsa(
        input: inputText,
        privateKey: pair.privateKey,
      );
      final invalidSig = Uint8List.fromList(validSig)..[0] ^= 0xFF;

      await File(
        p.join(dir.path, 'public.pem'),
      ).writeAsString(pair.publicKey.asPemString);
      await File(p.join(dir.path, 'input.txt')).writeAsString(inputText);
      await File(p.join(dir.path, 'valid.sign')).writeAsBytes(validSig);
      await File(p.join(dir.path, 'invalid.sign')).writeAsBytes(invalidSig);

      Future<ProcessResult> runVerifier(String signatureFile) =>
          Process.run('docker', [
            'run',
            '--rm',
            '--entrypoint=/project/app/dist/bin/signature_verifier',
            '-v',
            '${dir.path}:/tmp/sigtest:ro',
            'pub_app',
            'dgst',
            '-sha256',
            '-verify',
            '/tmp/sigtest/public.pem',
            '-signature',
            '/tmp/sigtest/$signatureFile',
            '/tmp/sigtest/input.txt',
          ]);

      final ok = await runVerifier('valid.sign');
      expect(ok.exitCode, equals(0), reason: '${ok.stdout}\n${ok.stderr}');
      expect(ok.stdout.toString().trim(), equals('Verified OK'));

      final bad = await runVerifier('invalid.sign');
      expect(bad.exitCode, equals(1), reason: '${bad.stdout}\n${bad.stderr}');
      expect(bad.stdout.toString().trim(), equals('Verification Failure'));
    });
  }, timeout: Timeout(Duration(minutes: 5)));
}
