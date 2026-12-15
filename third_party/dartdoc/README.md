# Dartdoc resource files

Vendoring resource files from `package:dartdoc` (`lib/resources`) at the `dartdocVersion` pinned in `app/lib/shared/versions.dart`.

While `dartdocVersion` is `9.0.11`, `resources/docs.dart.js` and `resources/docs.dart.js.map` are taken from `dart-lang/dartdoc` commit `08bff7daef9142ed6a2987f0f52608e4323fcee2` (https://github.com/dart-lang/dartdoc/pull/4328) to pick up the search-suggestion escaping fix without changing `styles.css` or `copy_button.dart`. Remove this note and the matching guard in `update-dartdoc-resources.sh` when bumping `dartdocVersion` to a release that includes that commit.

Vendored files can be updated by running:
`./update-dartdoc-resources.sh`
