<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261201-180602

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261201-180602** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a) is violated: a GitHub Actions expression is placed directly inside a run: script in the 'Update NVIDIA driver' step (shell: cmd). The offending line is `${{ github.action_path }}\..\..\scripts\driver_update.bat`. The fix is to use the GITHUB_ACTION_PATH environment variable instead, quoted for cmd: "%GITHUB_ACTION_PATH%\..\..\scripts\driver_update.bat". Another option is to pass the path in through an env: entry and quote it where it is used.

Locations:

- `action.yml:11`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In the 'Update NVIDIA driver' step (shell: cmd), I replaced the inline `${{ github.action_path }}` expression with the runner's `GITHUB_ACTION_PATH` environment variable, written the cmd way and quoted: "%GITHUB_ACTION_PATH%\..\..\scripts\driver_update.bat". The relative path to the script and the way it is run are the same as upstream. I haven't run the action to test this. Nothing else needed changing.

