// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';

import 'dart:io' show Platform;

import 'package:http/http.dart' as http;
import 'package:pub_integration/src/fake_test_context_provider.dart';
import 'package:pub_integration/src/pub_puppeteer_helpers.dart';
import 'package:pub_integration/src/test_browser.dart';
import 'package:puppeteer_screenshots/puppeteer_utils.dart';
import 'package:test/test.dart';

void main() {
  group('package admin page', () {
    late final TestContextProvider fakeTestScenario;
    final httpClient = http.Client();

    setUpAll(() async {
      fakeTestScenario = await TestContextProvider.start();
    });

    tearDownAll(() async {
      await fakeTestScenario.close();
      httpClient.close();
    });

    test('bulk tests', () async {
      final origin = fakeTestScenario.pubHostedUrl;
      // init server data
      await httpClient.post(
        Uri.parse('$origin/fake-test-profile'),
        body: json.encode({
          'testProfile': {
            'defaultUser': 'admin@pub.dev',
            'generatedPackages': [
              {'name': 'test_pkg'},
              {
                'name': 'deletion_pkg',
                'versions': [
                  {'version': '1.0.0'},
                  {'version': '1.1.0'},
                  {'version': '1.2.0'},
                ],
                'retractedVersions': ['1.1.0'],
              },
            ],
          },
        }),
      );

      final user = await fakeTestScenario.createTestUser(
        email: 'admin@pub.dev',
      );

      final githubRepository =
          Platform.environment['GITHUB_REPOSITORY'] ?? 'dart-lang/pub-dev';

      // github publishing
      await user.withBrowserPage((page) async {
        await page.gotoOrigin('/packages/test_pkg/admin');
        await page.takeScreenshots(
          prefix: 'package-page/admin-page',
          selector: 'body',
        );

        await page.waitAndClick('#-pkg-admin-automated-github-enabled');
        await page.waitForLayout([
          '#-pkg-admin-automated-github-repository',
          '#-pkg-admin-automated-github-tagpattern',
        ]);
        await page.waitFocusAndType(
          '#-pkg-admin-automated-github-repository',
          githubRepository,
        );
        await page.waitAndClick(
          '#-pkg-admin-automated-button',
          waitForOneResponse: true,
        );
        await page.waitAndClickOnDialogOk(waitForOneResponse: true);
        await page.reload();
        final value = await page.propertyValue(
          '#-pkg-admin-automated-github-repository',
          'value',
        );
        expect(value, githubRepository);
      });

      // disable manual publishing
      await user.withBrowserPage((page) async {
        await page.gotoOrigin('/packages/test_pkg/admin');

        await page.waitAndClick('#-pkg-admin-manual-publishing-enabled');
        await page.waitAndClick(
          '#-pkg-admin-automated-button',
          waitForOneResponse: true,
        );
        await page.waitAndClickOnDialogOk(waitForOneResponse: true);
        await page.reload();

        final value = await page.propertyValue(
          '#-pkg-admin-manual-publishing-enabled',
          'checked',
        );
        expect(value, false);
      });

      // request deletion and withdraw
      await user.withBrowserPage((page) async {
        await page.gotoOrigin('/packages/deletion_pkg/admin');
        await page.waitForLayout(['#-pkg-admin-deletion-section']);
        await page.takeScreenshots(
          prefix: 'package-page/admin-deletion-request-package',
          selector: '#-pkg-admin-deletion-section',
        );

        await page.waitAndClick('#-pkg-admin-deletion-scope-versions');
        await page.waitForLayout(['#-pkg-admin-deletion-versions-block']);
        await page.waitAndClick('#-pkg-admin-deletion-version-0');
        await page.select('#-pkg-admin-deletion-category', [
          'accidental-publish',
        ]);
        await page.waitFocusAndType(
          '#-pkg-admin-deletion-reason',
          'Published version by mistake before the release was ready.',
        );
        await page.waitAndClick('#-pkg-admin-deletion-acknowledge');
        await page.takeScreenshots(
          prefix: 'package-page/admin-deletion-request-versions',
          selector: '#-pkg-admin-deletion-section',
        );

        await page.waitAndClick('#-pkg-admin-deletion-submit-button');
        await page.waitAndClickOnDialogOk(waitForOneResponse: true);
        await page.waitAndClickOnDialogOk(waitForOneResponse: true);
        await page.waitForLayout(['#-pkg-admin-deletion-pending']);
        await page.takeScreenshots(
          prefix: 'package-page/admin-deletion-request-pending',
          selector: '#-pkg-admin-deletion-section',
        );

        await page.waitAndClick('#-pkg-admin-deletion-withdraw-button');
        await page.waitAndClickOnDialogOk(waitForOneResponse: true);
        await page.waitAndClickOnDialogOk(waitForOneResponse: true);
        await page.waitForLayout(['#-pkg-admin-deletion-form']);
      });

      // visit activity log page
      await user.withBrowserPage((page) async {
        await page.gotoOrigin('/packages/test_pkg/activity-log');
        await page.takeScreenshots(
          prefix: 'package-page/activity-log-page',
          selector: 'body',
        );
      });
    });
  }, timeout: Timeout.factor(testTimeoutFactor));
}
