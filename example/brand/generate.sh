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

# Previews, kept in the repo.
cp "$TMP/icon.svg" "$TMP/splash.svg" "$BRAND/"
"$TMP/svg2png" "$TMP/icon.svg" "$BRAND/icon.png" 512

# Android 8+: adaptive icon (vector) and Android 12+ splash.
cp "$TMP/ic_launcher_foreground.xml" "$TMP/ic_launcher_monochrome.xml" \
  "$TMP/splash_logo.xml" "$RES/drawable/"

# Android 7 and older: PNG icons.
for pair in mdpi:48 hdpi:72 xhdpi:96 xxhdpi:144 xxxhdpi:192; do
  "$TMP/svg2png" "$TMP/icon.svg" "$RES/mipmap-${pair%%:*}/ic_launcher.png" "${pair##*:}"
done

echo "Icon and splash updated in $RES"
