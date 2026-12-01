<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261130-201607

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261130-201607** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a) violation: a GitHub Actions expression is placed directly inside a run: script. In the 'Update NVIDIA driver' step (shell: cmd), the line is `${{ github.action_path }}\..\..\scripts\driver_update.bat`. The value is substituted into the script text before cmd parses it. Fix: use the runner-provided environment variable instead, e.g. `"%GITHUB_ACTION_PATH%\..\..\scripts\driver_update.bat"`.

Locations:

- `action.yml:11`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In the 'Update NVIDIA driver' step (shell: cmd) in action.yml, I replaced the inline ${{ github.action_path }} with the environment variable the runner already sets, quoted: "%GITHUB_ACTION_PATH%\..\..\scripts\driver_update.bat". The path is built the same way as upstream's and the batch file is still invoked the same way. Nothing was run to test this; it needs a Windows runner, and I did not confirm the scripts folder is present in the hardened copy.

