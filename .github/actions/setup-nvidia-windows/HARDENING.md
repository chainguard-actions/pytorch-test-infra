<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261217-001248

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261217-001248** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a) violation: a GitHub Actions expression is placed directly inside a run: block. The step 'Update NVIDIA driver' (shell: cmd) contains `${{ github.action_path }}\..\..\scripts\driver_update.bat`. The expression is substituted into the script text before cmd parses it. Fix: use the runner-provided env var instead, e.g. `call "%GITHUB_ACTION_PATH%\..\..\scripts\driver_update.bat"`.

Locations:

- `action.yml:11`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In action.yml, the 'Update NVIDIA driver' step (shell: cmd) had the ${{ github.action_path }} expression pasted straight into the script. I replaced it with the environment variable the runner already sets, as a quoted path: "%GITHUB_ACTION_PATH%\..\..\scripts\driver_update.bat". The relative path to the script is unchanged. I didn't add `call`, so the batch file runs the same way it did upstream and its exit code is still the step's result. A search confirms no ${{ }} expressions are left in the action. I haven't run the step on a Windows runner.

