#!/usr/bin/env bash
# Verify the toolchain needed for autonomous Android testing.
set -uo pipefail

SDK="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Android/Sdk}}"
ADB="$SDK/platform-tools/adb"
EMULATOR="$SDK/emulator/emulator"
ok=0

check() { # name, test-command
  if eval "$2" >/dev/null 2>&1; then
    echo "  ok   $1"
  else
    echo "  MISS $1"
    ok=1
  fi
}

echo "Preflight checks:"
check "adb"                "command -v adb || test -x '$ADB'"
check "emulator"           "command -v emulator || test -x '$EMULATOR'"
check "at least one AVD"   "[ -n \"\$('$EMULATOR' -list-avds 2>/dev/null | head -n1)\" ]"
check "maestro CLI"        "command -v maestro"
check "gradlew in repo"    "test -x ./gradlew"
check "java 17+"           "java -version 2>&1 | grep -Eq 'version \"(1[7-9]|[2-9][0-9])'"

echo
if [ "$ok" -ne 0 ]; then
  cat <<'EOF'
Some prerequisites are missing. Fixes:
  - adb / emulator / AVD : install via Android Studio > SDK Manager + Device Manager,
                           or set ANDROID_HOME to your SDK path.
  - maestro              : curl -fsSL https://get.maestro.dev | bash
  - mobile-mcp (separate): claude mcp add mobile-mcp -- npx -y @mobilenext/mobile-mcp@latest
  - java 17+             : required by Maestro.
EOF
  exit 1
fi
echo "All prerequisites present."
