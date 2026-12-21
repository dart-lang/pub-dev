// Copyright (c) 2022, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';

import 'package:_pub_shared/pubapi.dart';
import 'package:web/web.dart';

import '../_dom_helper.dart';
import '../web_util.dart';
import '_request_error.dart';

/// Wraps asynchronous server calls with an optional confirm window, a spinner,
/// error- and success handling.
Future<R?> rpc<R>({
  /// The optional confirmation question to ask before initiating the RPC.
  /// When confirmation is missing, the method returns `null`.
  String? confirmQuestion,

  /// The async RPC call. If this throws, the error will be displayed as a modal
  /// popup, and then it will be re-thrown (or `onError` will be called).
  required Future<R?> Function() fn,

  /// Message to show when the RPC returns without exceptions.
  required String? successMessage,

  /// Callback that will be called with the value of the RPC call, when it was
  /// successful.
  FutureOr<void> Function(R? value)? onSuccess,

  /// Callback that will be called with the error object, when executing
  /// `fn` was not successful. The return value of this callback will be used
  /// to return from the method.
  ///
  /// If not specified, the error will be thrown instead.
  FutureOr<R?> Function(Object error)? onError,

  /// Callbacks for specific error codes of the application. When the code of
  /// the failed request has a callback, it will be called with the error
  /// message instead of displaying the error (or calling `onError`), and its
  /// return value will be used to return from the method.
  Map<String, FutureOr<R?> Function(String message)> errorCodeHandlers =
      const {},
}) async {
  if (confirmQuestion != null &&
      !await modalConfirm(await markdown(confirmQuestion))) {
    return null;
  }

  // Capture key down events.
  final keyDownSubscription = window.onKeyDown.listen((event) {
    event.preventDefault();
    event.stopPropagation();
  });
  // Disable inputs and buttons that are not already disabled.
  final inputs = document
      .querySelectorAll('input')
      .toElementList<HTMLInputElement>()
      .where((e) => !e.disabled)
      .toList();
  final buttons = document
      .querySelectorAll('button')
      .toElementList<HTMLButtonElement>()
      .where((e) => !e.disabled)
      .toList();
  buttons.forEach((e) => e.disabled = true);
  inputs.forEach((e) => e.disabled = true);

  final spinner = _createSpinner();
  document.body!.append(spinner);

  Future<void> cancelSpinner() async {
    spinner.remove();
    await keyDownSubscription.cancel();
    buttons.forEach((e) => e.disabled = false);
    inputs.forEach((e) => e.disabled = false);
  }

  R? result;
  ({Exception exception, String message, String? code})? error;
  try {
    result = await fn();
  } on RequestException catch (e) {
    final asJson = requestExceptionJson(e);
    if (e.status == 401 && asJson.containsKey('go')) {
      final location = asJson['go'] as String;
      final locationUri = Uri.tryParse(location);
      if (locationUri != null && locationUri.toString().isNotEmpty) {
        await cancelSpinner();
        final errorObject = asJson['error'] as Map?;
        final message = errorObject?['message'];
        await modalWindow(
          titleText: 'Further consent needed.',
          content: HTMLParagraphElement()
            ..textContent = [
              if (message != null) message,
              'You will be redirected, please authorize the action.',
            ].join(' '),
          isQuestion: false,
        );

        final windowUri = Uri.parse(window.location.href);
        final newUri = Uri(
          scheme: windowUri.scheme,
          host: windowUri.host,
          port: windowUri.port,
          path: locationUri.path,
          query: locationUri.hasQuery ? locationUri.query : null,
        );
        window.location.assign(newUri.toString());
        return null;
      }
    }
    error = (
      exception: e,
      message: requestExceptionMessage(e),
      code: requestExceptionCode(e),
    );
  } catch (e) {
    error = (
      exception: Exception('Unexpected error: $e'),
      message: 'Unexpected error: $e',
      code: null,
    );
  } finally {
    await cancelSpinner();
  }

  if (error != null) {
    final errorCodeHandler = errorCodeHandlers[error.code];
    if (errorCodeHandler != null) {
      return await errorCodeHandler(error.message);
    }
    await modalWindow(
      titleText: 'Error',
      content: await markdown(error.message),
      isQuestion: false,
    );
    if (onError != null) {
      return await onError(error.exception);
    } else {
      throw error.exception;
    }
  }

  if (successMessage != null) {
    await modalWindow(
      titleText: 'Success',
      content: await markdown(successMessage),
      isQuestion: false,
    );
  }
  if (onSuccess != null) {
    await onSuccess(result);
  }
  return result;
}

Element _createSpinner() {
  final frame = HTMLDivElement()..className = 'spinner-frame';
  frame.append(HTMLDivElement()..className = 'spinner');
  return frame;
}
