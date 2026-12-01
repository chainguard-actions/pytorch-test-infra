<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261201-041850

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261201-041850** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a) is violated. A GitHub Actions expression is placed straight into a run: script in the 'Update NVIDIA driver' step: `${{ github.action_path }}\..\..\scripts\driver_update.bat`. Fix: set ACTION_PATH: ${{ github.action_path }} in the step's env: block, then use "%ACTION_PATH%\..\..\scripts\driver_update.bat" in the cmd script.

Locations:

- `action.yml:11`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Moved ${{ github.action_path }} into the step's env: block as ACTION_PATH. The cmd step now runs "%ACTION_PATH%\..\..\scripts\driver_update.bat", quoted so paths with spaces still work. Nothing else in the step changed.

