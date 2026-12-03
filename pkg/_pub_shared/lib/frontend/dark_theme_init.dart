// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

/// Synchronous `<head>` script that initializes `dark-theme` / `light-theme`
/// on `<html>` and updates `<meta name="color-scheme">` before first paint.
///
/// The exact UTF-8 bytes of this string are hashed into the `script-src`
/// Content-Security-Policy header (`'sha256-...'`) and allowlisted in
/// `html_validation.dart`.
///
/// Avoid `<`, `>`, and `&` so raw HTML output, parsed DOM text, and
/// XML-pretty-printed golden files contain the exact same characters.
const darkThemeInitScript =
    '(function(){'
    'var d=document,r=d.documentElement;'
    "var dark=r.classList.contains('dark-theme');"
    'if(!dark){'
    "if(!r.classList.contains('light-theme')){"
    'var c=null;'
    "try{c=window.localStorage.getItem('colorTheme');}catch(e){}"
    "if(c==='true'){dark=true;}"
    "else if(c!=='false'){"
    "try{dark=window.matchMedia('(prefers-color-scheme: dark)').matches;}catch(e){}"
    '}'
    '}'
    '}'
    'function apply(el,isDark){'
    "el.classList.toggle('dark-theme',isDark);"
    "el.classList.toggle('light-theme',!isDark);"
    '}'
    'function setMeta(isDark){'
    'var m=d.querySelector(\'meta[name="color-scheme"]\');'
    "if(m){m.content=isDark?'dark':'light';}"
    '}'
    'apply(r,dark);'
    'setMeta(dark);'
    "if(typeof MutationObserver==='undefined'){return;}"
    'function watchBody(b){'
    "apply(b,r.classList.contains('dark-theme'));"
    'new MutationObserver(function(){'
    "var bd=b.classList.contains('dark-theme');"
    "var bl=b.classList.contains('light-theme');"
    'if(bd!==bl){apply(r,bd);setMeta(bd);}'
    "}).observe(b,{attributes:true,attributeFilter:['class']});"
    '}'
    'if(d.body){watchBody(d.body);}'
    'else{'
    'var o=new MutationObserver(function(){'
    'if(d.body){o.disconnect();watchBody(d.body);}'
    '});'
    'o.observe(r,{childList:true});'
    '}'
    '})();';
