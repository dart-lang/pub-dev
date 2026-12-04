// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';

import 'package:_pub_shared/data/task_payload.dart';
import 'package:test/test.dart';

void main() {
  test('Payload omits null callbackUrl and falls back to pubHostedUrl', () {
    final payload = Payload(
      package: 'retry',
      pubHostedUrl: 'https://pub.dev',
      versions: [VersionTokenPair(version: '1.0.0', token: 'tok')],
    );

    final encoded = jsonDecode(jsonEncode(payload)) as Map<String, dynamic>;
    expect(encoded.containsKey('callbackUrl'), isFalse);
    expect(payload.callbackUrl, isNull);
    expect(payload.effectiveCallbackUrl, 'https://pub.dev');

    final decoded = Payload.fromJson(encoded);
    expect(decoded.callbackUrl, isNull);
    expect(decoded.effectiveCallbackUrl, 'https://pub.dev');
  });

  test('Payload preserves distinct callbackUrl across JSON round-trip', () {
    final payload = Payload(
      package: 'retry',
      pubHostedUrl: 'https://staging.pub.dev',
      callbackUrl: 'https://staging.pub.dev/_tasks/20261204t120000',
      versions: [VersionTokenPair(version: '1.0.0', token: 'tok')],
    );

    final encoded = jsonDecode(jsonEncode(payload)) as Map<String, dynamic>;
    expect(
      encoded['callbackUrl'],
      'https://staging.pub.dev/_tasks/20261204t120000',
    );

    final decoded = Payload.fromJson(encoded);
    expect(decoded.pubHostedUrl, 'https://staging.pub.dev');
    expect(
      decoded.callbackUrl,
      'https://staging.pub.dev/_tasks/20261204t120000',
    );
    expect(
      decoded.effectiveCallbackUrl,
      'https://staging.pub.dev/_tasks/20261204t120000',
    );
  });
}
