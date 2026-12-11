<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261210-213405

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261210-213405** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a), an expression placed directly in a run: block: the 'Update NVIDIA driver' step puts a ${{ }} expression straight into its cmd script: `${{ github.action_path }}\..\..\scripts\driver_update.bat`. The value is pasted into the script text before cmd parses it. Fix: map it to an env var (e.g. ACTION_PATH: ${{ github.action_path }}) and use it quoted, as "%ACTION_PATH%\..\..\scripts\driver_update.bat". You could also use the GITHUB_ACTION_PATH runner env var that is already set.

Locations:

- `action.yml:11`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Moved github.action_path into the step's env: block as ACTION_PATH. The cmd script now uses "%ACTION_PATH%\..\..\scripts\driver_update.bat" in quotes. The batch file is still started directly, as upstream does.

