// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:pub_package_reader/pub_package_reader.dart';
import 'package:test/test.dart';

void main() {
  group('checkProvenance', () {
    test('accepts omitted or false provenance', () {
      expect(checkProvenance('name: foo\nversion: 1.0.0\n'), isEmpty);
      expect(
        checkProvenance('name: foo\nversion: 1.0.0\nprovenance: false\n'),
        isEmpty,
      );
    });

    test('accepts provenance: true with a repository', () {
      expect(
        checkProvenance(
          'name: foo\nversion: 1.0.0\nrepository: https://github.com/org/foo\nprovenance: true\n',
        ),
        isEmpty,
      );
    });

    test('rejects non-boolean provenance', () {
      final issues = checkProvenance(
        'name: foo\nversion: 1.0.0\nprovenance: "yes"\n',
      ).toList();
      expect(issues, hasLength(1));
      expect(issues.first.message, contains('only a boolean value is allowed'));
    });

    test('rejects provenance: true without repository', () {
      final issues = checkProvenance(
        'name: foo\nversion: 1.0.0\nprovenance: true\n',
      ).toList();
      expect(issues, hasLength(1));
      expect(
        issues.first.message,
        contains('requires a non-empty `repository` field'),
      );
    });
  });
}
