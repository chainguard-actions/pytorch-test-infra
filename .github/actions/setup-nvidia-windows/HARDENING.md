<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261208-223425

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261208-223425** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a) violated: a GitHub Actions expression is placed straight into a run: script in the 'Update NVIDIA driver' step: `${{ github.action_path }}\..\..\scripts\driver_update.bat`. The value is filled in by template substitution before cmd parses the line. Fix: pass it through an env variable (e.g. env: ACTION_PATH: ${{ github.action_path }}) and reference it as "%ACTION_PATH%\..\..\scripts\driver_update.bat", or use the runner-provided GITHUB_ACTION_PATH env var, quoted.

Locations:

- `action.yml:11`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In the 'Update NVIDIA driver' step (shell: cmd), I took the ${{ github.action_path }} expression out of the run: line and put it in an ACTION_PATH env variable. The script is now called as "%ACTION_PATH%\..\..\scripts\driver_update.bat", which uses cmd's own variable syntax and is quoted, and points to the same script path as before. Nothing has been run or tested. scripts/driver_update.bat isn't in this hardened copy; the path assumes upstream's test-infra layout, same as the original did.

