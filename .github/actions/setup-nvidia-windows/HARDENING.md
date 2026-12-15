<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261214-225716

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261214-225716** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): a GitHub Actions expression is placed directly inside a run: block. Line: `${{ github.action_path }}\..\..\scripts\driver_update.bat` (shell: cmd). Fix: put the value in an env var (e.g. ACTION_PATH: ${{ github.action_path }}) and refer to it as "%ACTION_PATH%\..\..\scripts\driver_update.bat". You can also use the GITHUB_ACTION_PATH variable that the runner already sets.

Locations:

- `action.yml:11`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Moved github.action_path into the step's env as ACTION_PATH. The cmd step now runs "%ACTION_PATH%\..\..\scripts\driver_update.bat", using cmd's %VAR% syntax and quoting the path in case it contains spaces. I didn't add 'call', so the step behaves as upstream's did, including the exit code it returns. I haven't run the changed step.

