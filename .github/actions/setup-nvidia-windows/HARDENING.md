<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261208-132919

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261208-132919** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a) is violated: a GitHub Actions expression is placed straight into a run: script. The 'Update NVIDIA driver' step (shell: cmd) runs `${{ github.action_path }}\..\..\scripts\driver_update.bat`. The expression is filled in by YAML template substitution before cmd parses the line. Fix: map it to an env var (e.g. ACTION_PATH: ${{ github.action_path }}) and use the quoted "%ACTION_PATH%\..\..\scripts\driver_update.bat", or use the GITHUB_ACTION_PATH env var that the runner already sets.

Locations:

- `action.yml:11`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Moved ${{ github.action_path }} out of the cmd run: script into env ACTION_PATH, invoked as quoted "%ACTION_PATH%\..\..\scripts\driver_update.bat" (cmd syntax), preserving upstream's relative script path and direct invocation.

