// Copyright (c) 2017, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:web/web.dart';

import 'src/account.dart';
import 'src/foldable.dart';
import 'src/hoverable.dart';
import 'src/issues.dart';
import 'src/likes.dart';
import 'src/mobile_nav.dart';
import 'src/page_updater.dart';
import 'src/screenshot_carousel.dart';
import 'src/search.dart';
import 'src/widget/core/checkbox.dart';
import 'src/widget/core/text_area.dart';
import 'src/widget/widget.dart' show setupWidgets;

void main() {
  setupAccount();
  _setupAllEvents();
  setupPageUpdater(_setupAllEvents);
  // event triggered after a page is displayed:
  // - after the initial load or,
  // - from cache via back button.
  EventStreamProviders.pageShowEvent.forTarget(window).listen((_) {
    adjustQueryTextAfterPageShow();
  });
}

void _setupAllEvents() {
  setupSearch();
  setupFoldable();
  setupHoverable();
  setupMobileNav();
  setupIssues();
  setupLikes();
  setupLikesList();
  setupScreenshotCarousel();
  setupWidgets();
  setupCheckboxes();
  setupTextAreas();
  _setupDarkThemeButton();
}

void _setupDarkThemeButton() {
  final button = document.querySelector('button.-pub-theme-toggle');
  if (button != null) {
    button.onClick.listen((_) {
      final rootClasses = document.documentElement?.classList;
      final bodyClasses = document.body?.classList;
      final isCurrentlyDark =
          (rootClasses?.contains('dark-theme') ?? false) ||
          (bodyClasses?.contains('dark-theme') ?? false);
      final nextDark = !isCurrentlyDark;
      try {
        window.localStorage.setItem('colorTheme', nextDark ? 'true' : 'false');
      } catch (_) {
        // Ignore storage access errors (e.g. restricted browsing modes).
      }
      rootClasses?.toggle('dark-theme', nextDark);
      rootClasses?.toggle('light-theme', !nextDark);
      bodyClasses?.toggle('dark-theme', nextDark);
      bodyClasses?.toggle('light-theme', !nextDark);
      final meta =
          document.querySelector('meta[name="color-scheme"]')
              as HTMLMetaElement?;
      meta?.content = nextDark ? 'dark' : 'light';
    });
  }
}
