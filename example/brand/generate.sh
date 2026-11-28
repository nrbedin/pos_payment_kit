#!/usr/bin/env bash
# Regenerates the app icon and splash from draw.py. Runs on macOS: the PNG
# icons are rendered by svg2png.swift (AppKit).
#
#   example/brand/generate.sh     (or `make app-brand` at the repo root)
set -euo pipefail

BRAND="$(cd "$(dirname "$0")" && pwd)"
RES="$BRAND/../android/app/src/main/res"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

python3 "$BRAND/draw.py" "$TMP"
swiftc -O "$BRAND/svg2png.swift" -o "$TMP/svg2png"

# Previews, kept in the repo. The logos have a transparent background:
# logo.png for light backgrounds, logo-dark.png for dark ones.
cp "$TMP/icon.svg" "$TMP/logo.svg" "$TMP/logo-dark.svg" "$TMP/splash.svg" "$BRAND/"
"$TMP/svg2png" "$TMP/icon.svg" "$BRAND/icon.png" 512
"$TMP/svg2png" "$TMP/logo.svg" "$BRAND/logo.png" 512
"$TMP/svg2png" "$TMP/logo-dark.svg" "$BRAND/logo-dark.png" 512

# Flutter animated splash: the same paths, in Dart.
DART_OUT="$BRAND/../lib/app/modules/splash/presentation/widgets/brand_logo_paths.dart"
cp "$TMP/brand_logo_paths.dart" "$DART_OUT"
(cd "$BRAND/.." && ${FVM-fvm} dart format "$DART_OUT" >/dev/null)

# Android 8+: adaptive icon (vector) and Android 12+ splash.
cp "$TMP/ic_launcher_foreground.xml" "$TMP/ic_launcher_monochrome.xml" \
  "$TMP/splash_logo.xml" "$RES/drawable/"

# Android 7 and older: PNG icons.
for pair in mdpi:48 hdpi:72 xhdpi:96 xxhdpi:144 xxxhdpi:192; do
  "$TMP/svg2png" "$TMP/icon.svg" "$RES/mipmap-${pair%%:*}/ic_launcher.png" "${pair##*:}"
done

echo "Icon and splash updated in $RES"
