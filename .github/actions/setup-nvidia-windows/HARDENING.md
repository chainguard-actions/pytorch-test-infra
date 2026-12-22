<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261221-213042

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261221-213042** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a) violation: a GitHub Actions expression is placed directly inside a run: block. Line: `${{ github.action_path }}\..\..\scripts\driver_update.bat` (shell: cmd). The expression is substituted into the script text before cmd parses it. Fix: map it through env (e.g. env: ACTION_PATH: ${{ github.action_path }}) and use "%ACTION_PATH%\..\..\scripts\driver_update.bat" with the quotes, or use the runner-provided GITHUB_ACTION_PATH env var.

Locations:

- `action.yml:11`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Moved github.action_path into the env: block as ACTION_PATH and invoked the batch script as "%ACTION_PATH%\..\..\scripts\driver_update.bat" (quoted, cmd syntax).

