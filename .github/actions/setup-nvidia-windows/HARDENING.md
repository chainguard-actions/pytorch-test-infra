<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261223-191820

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261223-191820** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Sub-rule (a): a GitHub Actions expression is placed directly inside a run: block in the 'Update NVIDIA driver' step: `${{ github.action_path }}\..\..\scripts\driver_update.bat`. The expression is filled in by template substitution before the cmd shell parses the line. Fix: use the runner-provided environment variable instead, e.g. `"%GITHUB_ACTION_PATH%\..\..\scripts\driver_update.bat"`, or pass the value through env: and quote it.

Locations:

- `action.yml:11`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In the 'Update NVIDIA driver' step (shell: cmd), I replaced the inline `${{ github.action_path }}` expression with the runner's own environment variable. The line is now "%GITHUB_ACTION_PATH%\..\..\scripts\driver_update.bat", in quotes, so it points at the same script without filling text into the cmd line before it runs. I haven't run the action, so this is untested on a Windows runner. Nothing else in action.yml changed.

