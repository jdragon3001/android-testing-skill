# Maestro cheatsheet (for authoring flows)

A flow is a YAML file: an `appId:` header, `---`, then an ordered list of commands.
Maestro waits for elements automatically — do not add fixed `sleep`s.

## Selectors (in priority order)
```yaml
- tapOn:
    id: "login_button"     # 1st choice: resource-id, stable across copy/layout
- tapOn: "Log in"          # 2nd choice: visible text (shorthand form)
- tapOn:
    index: 0               # last resort: position; brittle
    text: "Item"
```
Find ids with `mobile_list_elements_on_screen` (mobile-mcp) or `maestro studio`.

## Common commands
```yaml
- launchApp: { clearState: true }   # clearState = fresh state each run
- stopApp
- tapOn: "..."            # also: doubleTapOn, longPressOn
- inputText: "hello"
- eraseText               # clear the focused field (optional: count)
- pressKey: Enter         # Enter, Backspace, Home, Lock, etc.
- back
- scroll                  # also: scrollUntilVisible
- swipe: { direction: UP }
- assertVisible: "Welcome"        # the actual *check* — use these liberally
- assertNotVisible: "Error"
- takeScreenshot: name            # saved into --debug-output artifacts
- openLink: "yourapp://deep/link" # deep links
```

## Waiting for async content (only when needed)
```yaml
- extendedWaitUntil:
    visible:
      id: "results_list"
    timeout: 10000
```

## Reusable sub-flows (DRY)
Put shared steps in their own file and call them:
```yaml
# flows/subflows/login.yaml
appId: com.yourcompany.app
---
- tapOn: { id: "email" }
- inputText: "test@example.com"
- tapOn: { id: "password" }
- inputText: "hunter2"
- tapOn: { id: "submit" }
```
```yaml
# in another flow
- runFlow: subflows/login.yaml
```

## Conditionals
```yaml
- runFlow:
    when:
      visible: "Accept cookies"
    commands:
      - tapOn: "Accept cookies"
```

## Tags (select subsets in CI)
```yaml
# at top of a flow, before ---
tags:
  - smoke
```
Run a subset: `maestro test flows/ --include-tags smoke`

## Running
```
maestro test flows/                       # run everything
maestro test flows/login.yaml             # one flow
maestro test flows/ --format junit --output report.xml --debug-output debug/
maestro studio                            # visual inspector to discover ids
```

Docs: https://docs.maestro.dev
