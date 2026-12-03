<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261203-022143

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261203-022143** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a) is violated: the expression `${{ github.action_path }}` is substituted straight into the text of a `run:` script (shell: cmd). The offending line is: `${{ github.action_path }}\..\..\scripts\driver_update.bat`. Fix: set ACTION_PATH: ${{ github.action_path }} in the step's env block, then call "%ACTION_PATH%\..\..\scripts\driver_update.bat" with the path in double quotes. The GITHUB_ACTION_PATH environment variable, written as "%GITHUB_ACTION_PATH%\..\..\scripts\driver_update.bat", also works.

Locations:

- `action.yml:11`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Moved github.action_path into the step's env as ACTION_PATH and invoked "%ACTION_PATH%\..\..\scripts\driver_update.bat" (quoted, cmd syntax) instead of inlining the expression.

