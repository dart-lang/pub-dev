// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:api_builder/_client_utils.dart' show RequestException;

/// Parses the body of the failed request as a JSON object.
///
/// Returns an empty map when the body is missing or it is not a JSON object,
/// e.g. when the HTML response was created by the load balancer and not by the
/// application.
Map<String, Object?> requestExceptionJson(RequestException e) {
  if (e.body == null) return const {};
  try {
    return e.bodyAsJson();
  } on FormatException {
    return const {};
  } on TypeError {
    return const {};
  }
}

/// Returns the error code of the application, or `null` if there isn't any.
String? requestExceptionCode(RequestException e) =>
    switch (requestExceptionJson(e)) {
      {'error': {'code': final String code}} => code,
      _ => null,
    };

/// Returns the message to display to the user about the failed request.
///
/// The message of the application is used when the response has any, otherwise
/// it is a generic message, without the content of the response body.
String requestExceptionMessage(RequestException e) =>
    _messageFromJson(requestExceptionJson(e)) ??
    switch (e.status) {
      429 =>
        'Too many requests, the action was not completed. '
            'Please wait a few minutes and try again.',
      _ =>
        'Unexpected error (status code ${e.status}). Please try again later.',
    };

String? _messageFromJson(Map<String, Object?> jsonBody) => switch (jsonBody) {
  {'error': {'message': final String errorMessage}} => errorMessage,
  // TODO: Remove after the server is migrated to return only `{'error': {'message': 'XX'}}`.
  {'message': final String errorMessage} => errorMessage,
  // TODO: Check if we ever send responses like this and remove if not.
  {'error': final String errorMessage} => errorMessage,
  _ => null,
};
