<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261215-213929

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261215-213929** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a) violation: the 'Update NVIDIA driver' step puts a GitHub Actions expression straight into its run: script (shell: cmd): `${{ github.action_path }}\..\..\scripts\driver_update.bat`. The template is filled in before cmd parses the line, so any metacharacters in the value would be read by the shell. Fix: use the runner-provided environment variable with quotes instead, e.g. `call "%GITHUB_ACTION_PATH%\..\..\scripts\driver_update.bat"`.

Locations:

- `action.yml:11`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In the 'Update NVIDIA driver' step (shell: cmd), replaced the inline ${{ github.action_path }} expression with the quoted runner env var "%GITHUB_ACTION_PATH%\..\..\scripts\driver_update.bat". Kept the direct invocation (no `call`) to match upstream behavior; the relative script path is unchanged.

