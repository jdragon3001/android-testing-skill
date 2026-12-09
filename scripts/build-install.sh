#!/usr/bin/env bash
# Build the debug APK and install it on the connected emulator.
# Override with MODULE=app VARIANT=Debug
set -euo pipefail

SDK="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Android/Sdk}}"
ADB="$(command -v adb || echo "$SDK/platform-tools/adb")"
MODULE="${MODULE:-app}"
VARIANT="${VARIANT:-Debug}"
variant_lc="$(printf '%s' "$VARIANT" | tr '[:upper:]' '[:lower:]')"

echo "Building ${MODULE}:assemble${VARIANT} ..."
./gradlew "${MODULE}:assemble${VARIANT}"

APK="$(find "${MODULE}/build/outputs/apk/${variant_lc}" -name '*.apk' 2>/dev/null | head -n1)"
[ -n "$APK" ] || { echo "APK not found under ${MODULE}/build/outputs/apk/${variant_lc}"; exit 1; }

echo "Installing $APK (-r reinstall, -g auto-grant permissions) ..."
"$ADB" install -r -g "$APK"
echo "Installed: $APK"
