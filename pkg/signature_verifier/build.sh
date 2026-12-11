#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

force=false
if [ "${1:-}" = "--force" ]; then
  force=true
fi

# Serialize concurrent invocations (e.g. parallel tests calling build.sh)
# so `dart build cli` does not race on `.dart_tool/hooks_runner/` or `dist/`.
if command -v flock >/dev/null 2>&1; then
  exec 9>.build.lock
  flock 9
fi

if [ "$force" = false ] && [ -x dist/bin/signature_verifier ] && [ -n "$(ls -A dist/lib 2>/dev/null)" ]; then
  if [ -z "$(find bin lib pubspec.yaml build.sh ../../pubspec.lock -newer dist/bin/signature_verifier 2>/dev/null)" ]; then
    exit 0
  fi
fi

tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT

# Build the CLI executable and its bundled native assets (`package:boring`).
dart build cli --output="$tmp_dir/build" -t bin/signature_verifier.dart

# Preserve the relative bin/ and lib/ layout required by Dart's native asset loader,
# replacing files atomically so concurrent callers never observe a missing binary.
mkdir -p dist/bin dist/lib
for f in "$tmp_dir/build/bundle/lib/"*; do
  [ -e "$f" ] || continue
  base="$(basename "$f")"
  cp "$f" "dist/lib/.$base.tmp.$$"
  mv -f "dist/lib/.$base.tmp.$$" "dist/lib/$base"
done
for existing in dist/lib/*; do
  [ -e "$existing" ] || continue
  base="$(basename "$existing")"
  if [ ! -e "$tmp_dir/build/bundle/lib/$base" ]; then
    rm -f "$existing"
  fi
done
cp "$tmp_dir/build/bundle/bin/signature_verifier" "dist/bin/.signature_verifier.tmp.$$"
mv -f "dist/bin/.signature_verifier.tmp.$$" "dist/bin/signature_verifier"
