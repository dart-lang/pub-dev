// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:pub_dev/service/csp/default_csp.dart';
import 'package:test/test.dart';

void main() {
  test('default CSP serialization', () {
    final csp = defaultContentSecurityPolicySerialized;
    expect(csp, contains("default-src 'self'"));
    expect(csp, contains('upgrade-insecure-requests'));
    expect(csp, contains('report-to csp-endpoint'));
    expect(csp, contains('report-uri /api/csp-report'));
    expect(csp, contains("frame-ancestors 'none'"));
    expect(csp, contains("base-uri 'self'"));
    expect(csp, contains("form-action 'self'"));
    final directives = csp.split('; ');
    expect(
      directives,
      contains(
        "script-src 'self' https://tagmanager.google.com https://www.googletagmanager.com/ https://www.google-analytics.com/ https://apis.google.com/ https://www.gstatic.com/glue/cookienotificationbar/cookienotificationbar.min.js https://www.gstatic.com/feedback/js/help/prod/service/lazy.min.js https://www.gstatic.com/uservoice/surveys/resources/",
      ),
    );
    expect(
      csp,
      contains(
        "frame-src 'self' https://www.googletagmanager.com/ https://accounts.google.com/ https://*.clients6.google.com",
      ),
    );
    expect(
      csp,
      contains(
        "connect-src 'self' https://*.google-analytics.com https://*.analytics.google.com https://*.googletagmanager.com https://*.g.doubleclick.net https://www.google.com/ https://apis.google.com/ https://gstatic.com https://*.gstatic.com https://*.clients6.google.com",
      ),
    );

    // Check that it's correctly formatted with semicolons and spaces
    expect(csp, contains('; '));

    // Check for some other directives
    expect(
      csp,
      contains(
        "font-src 'self' data: https://fonts.googleapis.com/ https://fonts.gstatic.com/",
      ),
    );
  });
}
