<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261218-182821

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261218-182821** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Sub-rule (a): a GitHub Actions expression is placed directly inside a run: block. Offending line: `${{ github.action_path }}\..\..\scripts\driver_update.bat`. The expression is filled in before cmd parses the script, so any shell metacharacters in the value get executed. Fix: pass the value in through an env var (for example GITHUB_ACTION_PATH, which the runner already sets) and reference it quoted, as in "%GITHUB_ACTION_PATH%\..\..\scripts\driver_update.bat".

Locations:

- `action.yml:11`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In action.yml, the cmd step no longer puts github.action_path straight into the run: script. The value now goes into the step's env as ACTION_PATH, and the script calls "%ACTION_PATH%\..\..\scripts\driver_update.bat". The path is quoted, which is the correct form for cmd. Nothing was run to test the change.

