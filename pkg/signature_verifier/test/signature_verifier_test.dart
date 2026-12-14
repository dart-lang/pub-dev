// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:signature_verifier/signature_verifier.dart';
import 'package:test/test.dart';
import 'package:webcrypto/webcrypto.dart';

void main() {
  late String publicKeyPem;
  late Uint8List validSignature;
  final input = utf8.encode('test-data');

  setUpAll(() async {
    final keyPair = await RsassaPkcs1V15PrivateKey.generateKey(
      2048,
      BigInt.from(65537),
      Hash.sha256,
    );

    final spki = await keyPair.publicKey.exportSpkiKey();
    final base64Spki = base64.encode(spki);
    publicKeyPem =
        '-----BEGIN PUBLIC KEY-----\n$base64Spki\n-----END PUBLIC KEY-----';

    validSignature = await keyPair.privateKey.signBytes(input);
  });

  group('verifyRsaSignature', () {
    test('verifies valid signature', () async {
      final isValid = await verifyRsaSignature(
        publicKeyPem: publicKeyPem,
        signature: validSignature,
        input: Stream.fromIterable([input.sublist(0, 4), input.sublist(4)]),
      );
      expect(isValid, isTrue);
    });

    test('fails on modified input', () async {
      final isValid = await verifyRsaSignature(
        publicKeyPem: publicKeyPem,
        signature: validSignature,
        input: Stream.value(utf8.encode('wrong-data')),
      );
      expect(isValid, isFalse);
    });

    test('fails on modified signature', () async {
      final modifiedSignature = Uint8List.fromList(validSignature);
      modifiedSignature[0] ^= 0xFF;

      final isValid = await verifyRsaSignature(
        publicKeyPem: publicKeyPem,
        signature: modifiedSignature,
        input: Stream.value(input),
      );
      expect(isValid, isFalse);
    });

    test('returns false on empty signature', () async {
      final isValid = await verifyRsaSignature(
        publicKeyPem: publicKeyPem,
        signature: const [],
        input: Stream.value(input),
      );
      expect(isValid, isFalse);
    });

    test('returns false on truncated signature', () async {
      final isValid = await verifyRsaSignature(
        publicKeyPem: publicKeyPem,
        signature: validSignature.sublist(0, 16),
        input: Stream.value(input),
      );
      expect(isValid, isFalse);
    });

    test('throws FormatException on empty public key', () {
      expect(
        () => verifyRsaSignature(
          publicKeyPem: '',
          signature: validSignature,
          input: Stream.value(input),
        ),
        throwsA(isA<FormatException>()),
      );
    });

    test('throws FormatException on invalid PEM format', () {
      expect(
        () => verifyRsaSignature(
          publicKeyPem: 'not-a-pem',
          signature: validSignature,
          input: Stream.value(input),
        ),
        throwsA(isA<FormatException>()),
      );
    });

    test('throws FormatException on non-RSA SPKI key', () async {
      final ecPair = await EcdsaPrivateKey.generateKey(EllipticCurve.p256);
      final ecSpki = await ecPair.publicKey.exportSpkiKey();
      final ecPem =
          '-----BEGIN PUBLIC KEY-----\n${base64.encode(ecSpki)}\n-----END PUBLIC KEY-----';

      await expectLater(
        verifyRsaSignature(
          publicKeyPem: ecPem,
          signature: validSignature,
          input: Stream.value(input),
        ),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('CLI integration', () {
    setUpAll(() async {
      final buildResult = await Process.run('bash', ['build.sh']);
      if (buildResult.exitCode != 0) {
        throw Exception(
          'Building signature_verifier failed with exitCode ${buildResult.exitCode}\n'
          'STDOUT: ${buildResult.stdout}\n'
          'STDERR: ${buildResult.stderr}',
        );
      }
    });

    test('verifies valid and invalid signatures via CLI binary', () async {
      final tempDir = await Directory.systemTemp.createTemp('sig_verifier_');
      addTearDown(() => tempDir.delete(recursive: true));

      final pubKeyFile = File('${tempDir.path}/public.pem')
        ..writeAsStringSync(publicKeyPem);
      final inputFile = File('${tempDir.path}/input.txt')
        ..writeAsBytesSync(input);
      final validSigFile = File('${tempDir.path}/valid.sign')
        ..writeAsBytesSync(validSignature);
      final badSigBytes = Uint8List.fromList(validSignature)..[0] ^= 0xFF;
      final badSigFile = File('${tempDir.path}/bad.sign')
        ..writeAsBytesSync(badSigBytes);
      final emptySigFile = File('${tempDir.path}/empty.sign')
        ..writeAsBytesSync(const []);

      final ok = await Process.run('./dist/bin/signature_verifier', [
        'dgst',
        '-sha256',
        '-verify',
        pubKeyFile.path,
        '-signature',
        validSigFile.path,
        inputFile.path,
      ]);
      expect(ok.exitCode, equals(0));
      expect(ok.stdout.toString().trim(), equals('Verified OK'));

      final bad = await Process.run('./dist/bin/signature_verifier', [
        'dgst',
        '-sha256',
        '-verify',
        pubKeyFile.path,
        '-signature',
        badSigFile.path,
        inputFile.path,
      ]);
      expect(bad.exitCode, equals(1));
      expect(bad.stdout.toString().trim(), equals('Verification Failure'));

      final empty = await Process.run('./dist/bin/signature_verifier', [
        'dgst',
        '-sha256',
        '-verify',
        pubKeyFile.path,
        '-signature',
        emptySigFile.path,
        inputFile.path,
      ]);
      expect(empty.exitCode, equals(1));
      expect(empty.stdout.toString().trim(), equals('Verification Failure'));
    });

    test('reports failure on non-existent files', () async {
      final result = await Process.run('./dist/bin/signature_verifier', [
        'dgst',
        '-sha256',
        '-verify',
        'non-existent',
        '-signature',
        'non-existent',
        'non-existent',
      ]);
      expect(result.exitCode, equals(1));
      expect(result.stderr.toString(), contains('PathNotFoundException'));
    });

    test('exits with code 2 on invalid arguments', () async {
      final result = await Process.run('./dist/bin/signature_verifier', [
        'dgst',
        '-unknown',
      ]);
      expect(result.exitCode, equals(2));
      expect(result.stderr.toString(), contains('Usage:'));
    });
  });
}
