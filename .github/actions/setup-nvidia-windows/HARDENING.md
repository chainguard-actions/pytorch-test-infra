<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261203-172100

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261203-172100** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a) violated: a GitHub Actions expression is placed directly inside a run: script in the 'Update NVIDIA driver' step. Offending line: `${{ github.action_path }}\..\..\scripts\driver_update.bat`. Fix: use the runner-provided %GITHUB_ACTION_PATH% env var (or pass the value through env:) and quote it, e.g. `"%GITHUB_ACTION_PATH%\..\..\scripts\driver_update.bat"`.

Locations:

- `action.yml:11`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In the 'Update NVIDIA driver' step (shell: cmd), I replaced the inline ${{ github.action_path }} expression with the runner's own GITHUB_ACTION_PATH environment variable, written as %GITHUB_ACTION_PATH% because the step runs under cmd. The path is in double quotes and still points to the same relative script (..\..\scripts\driver_update.bat). Nothing else changed. I did not run the action to test this.

