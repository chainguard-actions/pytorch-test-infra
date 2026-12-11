<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261211-003156

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261211-003156** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a) is violated: a GitHub Actions expression is placed directly inside a run: block in the 'Update NVIDIA driver' step (shell: cmd). The offending line is `${{ github.action_path }}\..\..\scripts\driver_update.bat`. GitHub inserts the expression into the script text before cmd parses it. The value is a runner-controlled path, so the real risk is low, but the check forbids any expression inside a run: block. Fix: use the %GITHUB_ACTION_PATH% environment variable in quotes, e.g. "%GITHUB_ACTION_PATH%\..\..\scripts\driver_update.bat".

Locations:

- `action.yml:11`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In action.yml, the 'Update NVIDIA driver' step (shell: cmd) no longer puts the ${{ github.action_path }} expression in the script text. It now uses the quoted runner variable instead: "%GITHUB_ACTION_PATH%\..\..\scripts\driver_update.bat". The relative path to the batch script is the same as upstream's. Not tested by running the step.

