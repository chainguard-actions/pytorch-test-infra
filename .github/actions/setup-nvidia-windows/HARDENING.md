<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261130-212134

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261130-212134** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a), direct expression interpolation: the 'Update NVIDIA driver' step puts a GitHub Actions expression straight into its run: script: `${{ github.action_path }}\..\..\scripts\driver_update.bat`. The template is filled in before the cmd shell parses the line. Pass the path through the GITHUB_ACTION_PATH environment variable instead and quote it, e.g. `"%GITHUB_ACTION_PATH%\..\..\scripts\driver_update.bat"`.

Locations:

- `action.yml:11`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In action.yml, the 'Update NVIDIA driver' step (shell: cmd) used `${{ github.action_path }}` directly in the script. It now uses the GITHUB_ACTION_PATH environment variable that the runner sets, written as "%GITHUB_ACTION_PATH%\..\..\scripts\driver_update.bat" in quotes. The relative path to the scripts directory is the same as upstream's. The hardened directory only has action.yml; the scripts it calls are in the upstream repo two directories up from this action.

