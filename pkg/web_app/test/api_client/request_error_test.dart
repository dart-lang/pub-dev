// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';

import 'package:api_builder/_client_utils.dart' show RequestException;
import 'package:test/test.dart';
import 'package:web_app/src/api_client/_request_error.dart';

void main() {
  RequestException exception(int status, String body) =>
      RequestException(status, {}, utf8.encode(body));

  test('429 with HTML body from the load balancer', () {
    final e = exception(
      429,
      '<!doctype html><meta charset="utf-8"><title>429</title>429 Too Many Requests',
    );
    expect(requestExceptionJson(e), isEmpty);
    expect(
      requestExceptionMessage(e),
      'Too many requests, the action was not completed. '
      'Please wait a few minutes and try again.',
    );
  });

  test('429 with the message of the application', () {
    final e = exception(
      429,
      '{"error": {"code": "RateLimit", "message": "The operation is blocked."}}',
    );
    expect(requestExceptionMessage(e), 'The operation is blocked.');
  });

  test('invalid input with the message of the application', () {
    final e = exception(
      400,
      '{"error": {"code": "InvalidInput", "message": "Bad `repository`."}}',
    );
    expect(requestExceptionMessage(e), 'Bad `repository`.');
  });

  test('error code', () {
    expect(
      requestExceptionCode(exception(400, '{"error": {"code": "X"}}')),
      'X',
    );
    for (final body in ['<html></html>', '{}', '{"error": "text"}']) {
      expect(requestExceptionCode(exception(400, body)), isNull);
    }
  });

  test('bodies that are not JSON objects', () {
    final expected =
        'Unexpected error (status code 502). Please try again later.';
    for (final body in ['', '<html></html>', '[]', '"text"', 'null', '{}']) {
      expect(requestExceptionMessage(exception(502, body)), expected);
    }
    expect(
      requestExceptionMessage(RequestException(502, {}, [0xff, 0xfe])),
      expected,
    );
    expect(requestExceptionMessage(RequestException(502, {})), expected);
  });
}
