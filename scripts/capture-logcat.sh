#!/usr/bin/env bash
# Dump recent device logs for diagnosis. Optionally filter to a package's PID.
# Usage: capture-logcat.sh [appId]
set -euo pipefail

SDK="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Android/Sdk}}"
ADB="$(command -v adb || echo "$SDK/platform-tools/adb")"
APP_ID="${1:-}"
REPORT_DIR="${REPORT_DIR:-test-results}"
mkdir -p "$REPORT_DIR"
OUT="$REPORT_DIR/logcat.txt"

# Snapshot the existing buffer (don't stream) so this returns immediately.
if [ -n "$APP_ID" ]; then
  PID="$("$ADB" shell pidof "$APP_ID" 2>/dev/null | tr -d '\r' | awk '{print $1}')"
  if [ -n "${PID:-}" ]; then
    echo "Capturing logcat for $APP_ID (pid $PID) -> $OUT"
    "$ADB" logcat -d --pid="$PID" > "$OUT" || "$ADB" logcat -d > "$OUT"
  else
    echo "$APP_ID not running; capturing full buffer + crash log -> $OUT"
    "$ADB" logcat -d > "$OUT"
  fi
else
  echo "Capturing full logcat buffer -> $OUT"
  "$ADB" logcat -d > "$OUT"
fi

# Always grab the crash buffer too — most useful signal for an autonomous fix loop.
echo "--- crash buffer ---" >> "$OUT"
"$ADB" logcat -d -b crash >> "$OUT" 2>/dev/null || true
echo "Wrote $OUT ($(wc -l < "$OUT") lines)"
