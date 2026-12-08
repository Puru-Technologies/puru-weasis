#!/bin/bash
# Local puru.V app image on macOS, for visual checks only (no installer, unsigned).
# Prerequisites: JDK 25+ (JAVA_HOME) and, from the repo root:
#   mvn -B install -DskipTests && mvn -B -f weasis-distributions clean package
# Usage: puru/package/build-local-mac.sh   → puru/target/puru.V.app
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/../.." && pwd)
NATIVE_ZIP="$ROOT/weasis-distributions/target/native-dist/weasis-native.zip"
WORK="$ROOT/puru/target"
[[ -f "$NATIVE_ZIP" ]] || { echo "Missing $NATIVE_ZIP — build weasis-distributions first" >&2; exit 1; }

rm -rf "$WORK" && mkdir -p "$WORK"
unzip -q -o "$NATIVE_ZIP" -d "$WORK/native"
BIN="$WORK/native/bin-dist/weasis"
SCRIPT="$WORK/native/build/script"
ARCH=$(uname -m); [[ "$ARCH" == "arm64" ]] && WARC="aarch64" || WARC="x86-64"

# Keep only this Mac's native libraries (as build-installer.yml does per platform).
rm -f "$BIN"/*.jar.pack.gz
find "$BIN"/bundle/weasis-opencv-core-* -type f ! -name "*-macosx-$WARC-*" -exec rm -f {} \;
find "$BIN"/bundle/jogamp-* -type f ! -name "*-macosx-$WARC-*" ! -name "jogamp-[0-9]*" -exec rm -f {} \;

# puru.V overlay
cp -f "$ROOT"/puru/branding/images/* "$BIN/resources/images/"
cp -f "$ROOT"/puru/branding/svg/logo/* "$BIN/resources/svg/logo/"   # in-app logo (Dock/taskbar, About box)
cp -f "$ROOT/puru/branding/config/puru-ext.json" "$BIN/conf/"
cp -f "$ROOT/puru/package/launch-options-site.sh" "$SCRIPT/"
RES="$WORK/res" && mkdir -p "$RES"
cp -f "$ROOT/puru/package/macosx/puru.V.icns" "$ROOT/puru/package/macosx/Info.plist" "$RES/"

# shellcheck disable=SC1091
source "$SCRIPT/launch-options.sh" macosx
VERSION=$(awk -F'[<>]' '/<revision>/{print $3; exit}' "$ROOT/weasis-parent/pom.xml")

"$JAVA_HOME/bin/jpackage" --type app-image --input "$BIN" --dest "$WORK" --name "puru.V" \
  --main-jar weasis-launcher.jar --main-class org.weasis.launcher.AppLauncher --add-modules "$JDK_MODULES" \
  --resource-dir "$RES" --icon "$RES/puru.V.icns" --app-version "$VERSION" \
  --mac-package-identifier "org.weasis.launcher" \
  "${customOptions[@]}" "${commonOptions[@]}"

echo "Built $WORK/puru.V.app"
