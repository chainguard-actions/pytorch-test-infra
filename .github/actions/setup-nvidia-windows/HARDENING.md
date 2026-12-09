<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261208-194157

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261208-194157** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Sub-rule (a): a GitHub Actions expression is placed directly inside a run: block. The 'Update NVIDIA driver' step runs `${{ github.action_path }}\..\..\scripts\driver_update.bat` (shell: cmd). The value is substituted into the script text before the shell runs. Fix: map github.action_path to an env var such as ACTION_PATH and call "%ACTION_PATH%\..\..\scripts\driver_update.bat" instead, or use the built-in GITHUB_ACTION_PATH env var.

Locations:

- `action.yml:11`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

I moved github.action_path out of the cmd run: script and into the step's env as ACTION_PATH. The step now calls "%ACTION_PATH%\..\..\scripts\driver_update.bat". The path is quoted so a directory name with spaces still works, and the script is called without 'call', as upstream did. Nothing has been run yet. I didn't check that ..\..\scripts\driver_update.bat exists in the hardened checkout; the path layout is unchanged from upstream.

