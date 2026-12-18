<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261218-031306

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261218-031306** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a) is broken: a GitHub Actions expression is placed straight into a run: script. The 'Update NVIDIA driver' step (shell: cmd) runs `${{ github.action_path }}\..\..\scripts\driver_update.bat`. The expression is filled in before the shell parses the line. To fix it, use the GITHUB_ACTION_PATH environment variable inside quotes instead: "%GITHUB_ACTION_PATH%\..\..\scripts\driver_update.bat".

Locations:

- `action.yml:11`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In action.yml, the 'Update NVIDIA driver' step (shell: cmd) put ${{ github.action_path }} directly into the script. It now uses the runner's environment variable, quoted: "%GITHUB_ACTION_PATH%\..\..\scripts\driver_update.bat". Same script, same relative path; nothing else changed. Not run on a Windows runner. Not checked: the script lives two folders above the action (.github/scripts in upstream), so the step fails if the published action doesn't include that folder, as it would have before this change.

