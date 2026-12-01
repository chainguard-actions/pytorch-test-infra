<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261130-221525

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261130-221525** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a), direct expression interpolation: the 'Update NVIDIA driver' step puts a GitHub Actions expression straight into a run: script (shell: cmd): `${{ github.action_path }}\..\..\scripts\driver_update.bat`. The value is substituted into the script text before cmd parses it. Fix: map it through env (e.g. `env: ACTION_PATH: ${{ github.action_path }}`) and call it quoted as "%ACTION_PATH%\..\..\scripts\driver_update.bat". cmd has no built-in GITHUB_ACTION_PATH variable for composite steps, so the env mapping is required.

Locations:

- `action.yml:11`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In the 'Update NVIDIA driver' step (shell: cmd), the run: script no longer contains ${{ github.action_path }} directly. The step now passes it in through env as ACTION_PATH and runs the script as "%ACTION_PATH%\..\..\scripts\driver_update.bat". The quotes keep the path working if it contains spaces. I haven't run the action to test this.

