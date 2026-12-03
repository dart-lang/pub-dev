// Copyright (c) 2024, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Run synchronously in `<head>` so the theme class on `<html>` and the
// `color-scheme` meta tag are set before first paint.
(function () {
  const doc = document;
  const root = doc.documentElement;
  let isDark = root.classList.contains('dark-theme');

  if (!isDark && !root.classList.contains('light-theme')) {
    let colorTheme = null;
    try {
      colorTheme = window.localStorage.getItem('colorTheme');
    } catch (e) {
      // Ignore storage access errors (e.g. restricted browsing modes).
    }

    if (colorTheme === 'true') {
      isDark = true;
    } else if (colorTheme !== 'false') {
      try {
        isDark = window.matchMedia('(prefers-color-scheme: dark)').matches;
      } catch (e) {
        // Ignore errors when media query matching is not supported.
      }
    }
  }

  function applyTheme(element, dark) {
    element.classList.toggle('dark-theme', dark);
    element.classList.toggle('light-theme', !dark);
  }

  function updateColorSchemeMeta(dark) {
    const meta = doc.querySelector('meta[name="color-scheme"]');
    if (meta) {
      meta.content = dark ? 'dark' : 'light';
    }
  }

  applyTheme(root, isDark);
  updateColorSchemeMeta(isDark);

  if (typeof MutationObserver === 'undefined') {
    return;
  }

  // Mirror theme classes onto `<body>` and follow changes made there
  // (e.g. dartdoc's bundled `#theme-button` handler toggles classes on `body`).
  function watchBody(body) {
    applyTheme(body, root.classList.contains('dark-theme'));
    new MutationObserver(function () {
      const bodyDark = body.classList.contains('dark-theme');
      const bodyLight = body.classList.contains('light-theme');
      if (bodyDark !== bodyLight) {
        applyTheme(root, bodyDark);
        updateColorSchemeMeta(bodyDark);
      }
    }).observe(body, { attributes: true, attributeFilter: ['class'] });
  }

  if (doc.body) {
    watchBody(doc.body);
  } else {
    const observer = new MutationObserver(function () {
      if (doc.body) {
        observer.disconnect();
        watchBody(doc.body);
      }
    });
    observer.observe(root, { childList: true });
  }
})();
