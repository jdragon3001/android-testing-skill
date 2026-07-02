---
name: android-testing
description: >-
  Autonomously test the Android app in this repo on a headless emulator. Use this
  skill WHENEVER the user asks to test, smoke-test, regression-test, "try the app",
  reproduce a bug on device, verify a screen/flow, or check that a change works on
  Android. Drives the emulator live via the mobile-mcp tools and captures repeatable
  Maestro flows. Use it even if the user doesn't say "emulator" or "Maestro" by name.
---

# Android Autonomous Testing Harness

This skill lets you build, install, and exercise the app on a headless Android
emulator without human intervention, then capture what you verified as repeatable
Maestro flows.

## When to use this
- "Test the login flow" / "make sure checkout still works"
- "Did my change break anything? run the smoke tests"
- "Reproduce this bug on a device"
- "Write a regression test for X"

## Prerequisites (verify once, fix if missing)
Run `scripts/preflight.sh`. It checks for: `adb` and `emulator` on PATH (or under
`$ANDROID_HOME`), at least one AVD, `maestro` CLI, and the `mobile-mcp` MCP server.
If `maestro` is missing: `curl -fsSL https://get.maestro.dev | bash`.
If `mobile-mcp` isn't registered: `claude mcp add mobile-mcp -- npx -y @mobilenext/mobile-mcp@latest`.

## The autonomous loop
Do these in order. Prefer the bundled scripts for the deterministic steps so you
don't burn context rediscovering commands.

1. **Boot the emulator (headless).** Run `scripts/boot-emulator.sh`. It reuses an
   already-running device, otherwise boots the first AVD (or `$AVD_NAME`) with
   `-no-window -no-audio -no-boot-anim`, waits on `sys.boot_completed`, and unlocks
   the screen. If it fails, read `/tmp/emulator-*.log`.

2. **Build & install.** Run `scripts/build-install.sh`. It runs
   `./gradlew app:assembleDebug`, finds the APK, and installs with `-r -g` (the `-g`
   auto-grants runtime permissions so dialogs don't block the run). Override module
   or variant with `MODULE=` / `VARIANT=`.

3. **Find the appId.** Read `applicationId` from `app/build.gradle` or
   `app/build.gradle.kts`. Every Maestro flow's `appId:` must match it. Confirm it's
   installed: `adb shell pm list packages | grep <appId>`.

4. **Explore live via mobile-mcp.** Use these tools to understand the current screen
   before scripting anything:
   - `mobile_launch_app` with the appId
   - `mobile_list_elements_on_screen` — returns elements with coordinates, text, and
     resource-ids. **Prefer this over screenshots** for deciding actions; it's
     structured and deterministic.
   - `mobile_take_screenshot` — use to confirm visual state or when the element list
     is ambiguous.
   - `mobile_click_on_screen_at_coordinates`, `mobile_type_keys`,
     `mobile_swipe_on_screen`, `mobile_press_button` (BACK/HOME/ENTER) — to interact.

5. **Capture the journey as a Maestro flow.** Translate the verified interaction into
   a YAML flow under `flows/`. **Selector priority: `id` > `text` > index.** Resource
   ids are stable across copy and layout changes; raw text and indexes are brittle.
   See `references/maestro-cheatsheet.md` for the command set and patterns. Start each
   flow with `launchApp: { clearState: true }` for a clean, deterministic state, and
   end meaningful steps with `assertVisible:` so the flow actually checks something
   rather than just navigating.

6. **Run the flows deterministically.** Run `scripts/run-tests.sh [flows_dir]`. It
   writes a JUnit report and debug artifacts (including screenshots) to
   `test-results/`. This is the command CI will run too.

7. **On failure, diagnose then fix.** Run `scripts/capture-logcat.sh` to dump the
   app's logs (filtered to the appId where possible). Read the Maestro debug output
   and logcat together, identify whether it's a test issue (bad selector, timing) or
   an app bug. If it's the app, edit the source, then go back to step 2. If it's the
   flow, repair the YAML and rerun step 6. Repeat until green.

8. **Report.** Summarize: which flows ran, pass/fail, what broke, and what you
   changed. Point to screenshots in `test-results/` for any failures.

## Authoring guidance
- Keep one user journey per flow file (`login.yaml`, `checkout.yaml`, `smoke.yaml`).
- Factor shared steps (login, dismiss-onboarding) into a sub-flow and call it with
  `runFlow:` so a change is made in one place.
- Don't add `sleep`/fixed waits — Maestro waits on elements automatically. If you
  truly need to wait for async content, use `extendedWaitUntil`.
- After adding a new flow, always run it once from clean state to confirm it passes
  before declaring done.

## Running unattended (no approval prompts)
For fully hands-off runs, the agent needs the relevant commands pre-approved. Either
whitelist `adb`, `emulator`, `gradlew`, `maestro`, and the `mobile-mcp` tools in the
project's permission settings, or run Claude Code with `--dangerously-skip-permissions`
**inside a sandbox/VM only**. See `references/autonomy-and-safety.md`.

## Safety boundaries
Run ONLY against a disposable emulator with test data and a test account — never a
real device or real user credentials. The MCP server can execute arbitrary UI and
shell actions on whatever device is connected, so confirm the target is an emulator
(`adb devices` shows `emulator-XXXX`) before driving it.
