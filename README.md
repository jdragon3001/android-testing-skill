# android-testing skill

A drop-in Claude Code skill that lets your coding agent autonomously test a native
Android app on a headless emulator: build → install → drive the UI → capture
repeatable Maestro flows → diagnose failures from logcat → fix → rerun.

## Install

1. Copy this whole folder into your repo:
   ```
   git clone https://github.com/jdragon3001/android-testing-skill /path/to/your-app/.claude/skills/android-testing
   chmod +x .claude/skills/android-testing/scripts/*.sh
   ```
2. Register the control-layer MCP server (once per machine):
   ```
   claude mcp add mobile-mcp -- npx -y @mobilenext/mobile-mcp@latest
   ```
3. Install Maestro if needed:
   ```
   curl -fsSL https://get.maestro.dev | bash
   ```
4. Restart Claude Code if it was already running (new top-level skill dirs are picked
   up on restart). Verify the toolchain:
   ```
   bash .claude/skills/android-testing/scripts/preflight.sh
   ```

## Use
Just ask, e.g. "smoke-test the app" or "write a regression test for the login flow
and run it." The skill triggers automatically. Customize `flows/smoke.yaml` with your
real `appId` and screens (find the appId with `grep applicationId app/build.gradle*`).

## Layout
```
android-testing/
├── SKILL.md                         # the harness logic (the autonomous loop)
├── scripts/
│   ├── preflight.sh                 # verify adb/emulator/AVD/maestro/java
│   ├── boot-emulator.sh             # headless emulator boot + wait-for-ready
│   ├── build-install.sh             # ./gradlew assembleDebug + adb install -r -g
│   ├── run-tests.sh                 # maestro test -> JUnit + screenshots
│   └── capture-logcat.sh            # device logs for the fix loop
├── flows/
│   └── smoke.yaml                   # example flow (edit appId + steps)
└── references/
    ├── maestro-cheatsheet.md        # command + selector reference
    └── autonomy-and-safety.md       # unattended runs, hook, CI, safety
```

## Stack
- **mobile-mcp** — live device control (accessibility-tree-first, screenshot
  fallback): https://github.com/mobile-next/mobile-mcp
- **Maestro** — repeatable YAML E2E flows, CI-friendly: https://maestro.dev

## Licence

[MIT](LICENSE). Uses [mobile-mcp](https://github.com/mobile-next/mobile-mcp) and [Maestro](https://maestro.mobile.dev), which keep their own licences. Not affiliated with Google or Anthropic.
