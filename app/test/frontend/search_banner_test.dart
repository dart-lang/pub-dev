// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';

import 'package:_pub_shared/data/completion.dart';
import 'package:pub_dev/frontend/templates/views/shared/search_banner.dart';
import 'package:test/test.dart';

void main() {
  test('completionDataJson suggests the plugin and WASM tags for is:', () {
    final data = CompletionData.fromJson(
      json.decode(completionDataJson()) as Map<String, Object?>,
    );
    final isRule = data.completions.firstWhere((r) => r.match.contains('is:'));
    expect(
      isRule.options,
      containsAll(['built-in-kotlin', 'swiftpm-plugin', 'wasm-ready']),
    );
  });
}
