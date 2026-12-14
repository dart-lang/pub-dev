// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:pem/pem.dart';
import 'package:webcrypto/webcrypto.dart';

/// Verifies whether [signature] is a valid RSASSA-PKCS1-v1_5 SHA-256 signature
/// for the bytes from [input] using the PEM-encoded SPKI RSA public key
/// [publicKeyPem].
///
/// Returns `false` if [signature] does not match [input], including when
/// [signature] is empty.
///
/// Throws a [FormatException] if [publicKeyPem] is not a valid PEM-encoded
/// SubjectPublicKeyInfo (SPKI) RSA public key.
Future<bool> verifyRsaSignature({
  required String publicKeyPem,
  required List<int> signature,
  required Stream<List<int>> input,
}) async {
  final publicKey = await _importRsaPublicKey(publicKeyPem);
  if (signature.isEmpty) {
    await input.drain<void>();
    return false;
  }
  return await publicKey.verifyStream(signature, input);
}

Future<RsassaPkcs1V15PublicKey> _importRsaPublicKey(String publicKeyPem) async {
  final List<List<int>> blocks;
  try {
    blocks = decodePemBlocks(PemLabel.publicKey, publicKeyPem);
  } on FormatException catch (e) {
    throw FormatException('Failed to parse PEM public key: ${e.message}');
  }
  if (blocks.length != 1) {
    throw FormatException(
      'Expected exactly one PUBLIC KEY PEM block, found ${blocks.length}.',
    );
  }

  try {
    return await RsassaPkcs1V15PublicKey.importSpkiKey(
      blocks.single,
      Hash.sha256,
    );
  } on OperationError catch (e) {
    throw FormatException('Failed to import RSA SPKI public key: $e');
  }
}
