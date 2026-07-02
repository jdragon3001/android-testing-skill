#!/usr/bin/env bash
# Boot an Android emulator headless and wait until it is fully ready.
# Usage: boot-emulator.sh [avd_name]   (or set AVD_NAME)
set -euo pipefail

SDK="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Android/Sdk}}"
ADB="$(command -v adb || echo "$SDK/platform-tools/adb")"
EMULATOR="$(command -v emulator || echo "$SDK/emulator/emulator")"
AVD_NAME="${1:-${AVD_NAME:-}}"
BOOT_TIMEOUT="${BOOT_TIMEOUT:-300}"

# Reuse an already-running device if present.
if "$ADB" devices | awk 'NR>1 && $2=="device"{found=1} END{exit !found}'; then
  echo "A device/emulator is already online; reusing it."
  "$ADB" devices
  exit 0
fi

if [ -z "$AVD_NAME" ]; then
  AVD_NAME="$("$EMULATOR" -list-avds | head -n1)"
  [ -n "$AVD_NAME" ] || { echo "No AVD found. Create one in Android Studio > Device Manager."; exit 1; }
fi

LOG="/tmp/emulator-${AVD_NAME}.log"
echo "Booting emulator '$AVD_NAME' (headless). Log: $LOG"
nohup "$EMULATOR" -avd "$AVD_NAME" \
  -no-window -no-audio -no-boot-anim -no-snapshot \
  -gpu swiftshader_indirect -accel auto \
  >"$LOG" 2>&1 &

echo "Waiting for device to come online..."
"$ADB" wait-for-device

echo "Waiting for full boot (timeout ${BOOT_TIMEOUT}s)..."
elapsed=0
until [ "$("$ADB" shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = "1" ]; do
  if [ "$elapsed" -ge "$BOOT_TIMEOUT" ]; then
    echo "Emulator did not finish booting in ${BOOT_TIMEOUT}s. See $LOG"
    exit 1
  fi
  sleep 2; elapsed=$((elapsed + 2))
done

# Dismiss the lock screen so the app is interactable.
"$ADB" shell input keyevent 82 >/dev/null 2>&1 || true
echo "Emulator '$AVD_NAME' booted and ready."
"$ADB" devices
