// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:io';

import 'package:signature_verifier/signature_verifier.dart';

/// Main entrypoint for the `signature_verifier` CLI tool.
///
/// Mimics the command-line flags of `openssl dgst`:
/// `signature_verifier dgst -sha256 -verify <pubKey.pem> -signature <sig.sign> <input.txt>`
Future<void> main(List<String> args) async {
  if (args.isEmpty || args[0] != 'dgst') {
    _printUsage();
    exitCode = 2;
    return;
  }

  var hasSha256 = false;
  String? pubKeyPath;
  String? sigPath;
  String? inPath;

  for (var i = 1; i < args.length; i++) {
    final arg = args[i];
    switch (arg) {
      case '-sha256':
        hasSha256 = true;
      case '-verify':
        if (i + 1 >= args.length || pubKeyPath != null) {
          _printUsage();
          exitCode = 2;
          return;
        }
        pubKeyPath = args[++i];
      case '-signature':
        if (i + 1 >= args.length || sigPath != null) {
          _printUsage();
          exitCode = 2;
          return;
        }
        sigPath = args[++i];
      default:
        if (arg.startsWith('-') || inPath != null) {
          _printUsage();
          exitCode = 2;
          return;
        }
        inPath = arg;
    }
  }

  if (!hasSha256 || pubKeyPath == null || sigPath == null || inPath == null) {
    _printUsage();
    exitCode = 2;
    return;
  }

  try {
    final pubKeyPem = await File(pubKeyPath).readAsString();
    final signatureBytes = await File(sigPath).readAsBytes();
    final isValid = await verifyRsaSignature(
      publicKeyPem: pubKeyPem,
      signature: signatureBytes,
      input: File(inPath).openRead(),
    );

    if (isValid) {
      stdout.writeln('Verified OK');
      exitCode = 0;
    } else {
      stdout.writeln('Verification Failure');
      exitCode = 1;
    }
  } on Exception catch (e) {
    stderr.writeln('Error: $e');
    exitCode = 1;
  }
}

void _printUsage() {
  stderr.writeln(
    'Usage: signature_verifier dgst -sha256 -verify <pubKey.pem> -signature <sig.sign> <input.txt>',
  );
}
