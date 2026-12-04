<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261203-165915

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261203-165915** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Sub-rule (a): a GitHub Actions expression is placed straight into a run: script. The 'Update NVIDIA driver' step runs `${{ github.action_path }}\..\..\scripts\driver_update.bat` (shell: cmd). The expression is filled in by template substitution before the shell sees it. Fix: pass it through an env: variable (e.g. ACTION_PATH: ${{ github.action_path }}) and use it quoted, as "%ACTION_PATH%\..\..\scripts\driver_update.bat".

Locations:

- `action.yml:11`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Moved github.action_path into env var ACTION_PATH for the cmd step and invoked the script as "%ACTION_PATH%\..\..\scripts\driver_update.bat" (quoted, cmd syntax).

