# Running unattended + safety

## Pre-approving commands (so runs don't pause for permission)

**Option A — scoped allowlist (recommended).** In `.claude/settings.json` (project)
or `~/.claude/settings.json` (personal), pre-approve only what this loop needs, e.g.
the bash scripts, the build/test tools, and the mobile-mcp tools. Keep it narrow.
Check current rules with `/permissions` inside Claude Code and add allow rules there.

**Option B — skip prompts entirely.** Launch with
`claude --dangerously-skip-permissions`. This removes ALL approval gates, so only do
it inside a disposable container/VM dedicated to this task.

## Closing the loop automatically (optional hook)
Add a hook that rebuilds + reinstalls after the agent edits app source, so the
"fix code -> retest" cycle needs no nudge. Example `.claude/settings.json`:
```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [
          { "type": "command",
            "command": "bash .claude/skills/android-testing/scripts/build-install.sh" }
        ]
      }
    ]
  }
}
```
(Adjust the matcher/path; remove if you'd rather the agent rebuild explicitly.)

## CI (GitHub Actions sketch)
Run the same scripts on every PR using an emulator runner + the Maestro action:
```yaml
jobs:
  android-e2e:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-java@v4
        with: { distribution: temurin, java-version: "17" }
      - name: Maestro
        uses: mobile-dev-inc/action-maestro-cloud@v1   # or install CLI directly
      - name: Emulator + tests
        uses: reactivecircus/android-emulator-runner@v2
        with:
          api-level: 34            # confirm Maestro supports your API level
          arch: x86_64
          script: |
            ./gradlew app:assembleDebug
            adb install -r -g app/build/outputs/apk/debug/app-debug.apk
            maestro test flows/ --format junit --output report.xml
```

## Safety boundaries (non-negotiable for hands-off runs)
- **Emulator only.** Confirm the target is an emulator (`adb devices` shows
  `emulator-XXXX`) before driving it. The MCP server executes arbitrary UI + shell
  actions on whatever device is connected.
- **No real credentials or data.** Use a throwaway test account and seeded data.
- **Sandbox `--dangerously-skip-permissions`.** Container/VM only, never your main
  machine session.
- **Pin versions.** Pin the mobile-mcp and Maestro versions you've vetted rather than
  always pulling `@latest` in unattended contexts.
