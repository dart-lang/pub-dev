// Copyright (c) 2021, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';

import 'package:_pub_shared/frontend/dark_theme_init.dart';
import 'package:crypto/crypto.dart' as crypto;

import '../../shared/env_config.dart';

final _none = <String>["'none'"];

/// CSP hash source authorizing the inline [darkThemeInitScript] `<script>`
/// block in `<head>`.
final darkThemeInitScriptCspHash =
    "'sha256-${base64.encode(crypto.sha256.convert(utf8.encode(darkThemeInitScript)).bytes)}'";

/// Content Security Policy (CSP) is an added layer of security that helps to
/// detect and mitigate certain types of attacks, including Cross Site Scripting
/// (XSS) and data injection attacks.
///
/// https://developer.mozilla.org/en-US/docs/Web/HTTP/CSP
final defaultContentSecurityPolicySerialized = _serializeCSP(null);

final _defaultContentSecurityPolicyMap = <String, List<String>>{
  'default-src': <String>["'self'"],
  'font-src': <String>[
    "'self'",
    'data:',
    'https://fonts.googleapis.com/',
    'https://fonts.gstatic.com/',
  ],
  'img-src': <String>[
    "'self'",
    'https:',
    'data:',
    if (envConfig.isRunningLocally) 'http://localhost:8081',
  ],
  'manifest-src': _none,
  'object-src': _none,
  'script-src': <String>[
    // See: https://developers.google.com/tag-manager/web/csp
    "'self'",
    darkThemeInitScriptCspHash,
    'https://tagmanager.google.com',
    'https://www.googletagmanager.com/',
    'https://www.google.com/',
    'https://www.google-analytics.com/',
    'https://ssl.google-analytics.com',
    'https://adservice.google.com/',
    'https://ajax.googleapis.com/',
    'https://apis.google.com/',
    'https://www.gstatic.com/',
    'https://gstatic.com',
    // required by Google Identity Services library
    // https://developers.google.com/identity/gsi/web/guides/get-google-api-clientid#content_security_policy
    'https://accounts.google.com/gsi/client',
  ],
  'style-src': <String>[
    "'self'",
    "'unsafe-inline'", // package page (esp. analysis tab) required is
    'https://fonts.googleapis.com/',
    'https://gstatic.com',
    'https://www.gstatic.com/',
    'https://tagmanager.google.com',
    // required by Google Identity Services library
    // https://developers.google.com/identity/gsi/web/guides/get-google-api-clientid#content_security_policy
    'https://accounts.google.com/gsi/style',
  ],
  'frame-src': <String>[
    "'self'",
    'https://www.googletagmanager.com/',
    'https://accounts.google.com/',
    'https://*.clients6.google.com',
  ],
  'connect-src': <String>[
    "'self'",
    'https://*.google-analytics.com',
    'https://*.analytics.google.com',
    'https://*.googletagmanager.com',
    'https://*.g.doubleclick.net',
    'https://www.google.com/',
    'https://apis.google.com/',
    'https://gstatic.com',
    'https://*.gstatic.com',
    'https://*.clients6.google.com',
  ],
  'frame-ancestors': _none,
  'base-uri': <String>["'self'"],
  'form-action': <String>["'self'"],
  'upgrade-insecure-requests': <String>[],
  'report-to': <String>['csp-endpoint'],
  'report-uri': <String>['/api/csp-report'],
};

/// Returns the serialized string of the CSP header.
String _serializeCSP(Map<String, String>? extraValues) {
  final keys = <String>{
    ..._defaultContentSecurityPolicyMap.keys,
    ...?extraValues?.keys,
  };
  return keys
      .map((key) {
        final list = _defaultContentSecurityPolicyMap[key] ?? <String>[];
        final extra = extraValues == null ? null : extraValues[key];
        final extraStr = (extra == null || extra.trim().isEmpty)
            ? ''
            : ' $extra';
        final content = '${list.join(' ')}$extraStr'.trim();
        return content.isEmpty ? key : '$key $content';
      })
      .join('; ');
}
