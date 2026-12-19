<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261219-021841

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-nvidia-windows/v20261219-021841** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a) violation: the expression `${{ github.action_path }}` is placed directly inside a `run:` script (shell: cmd). The offending line is `${{ github.action_path }}\..\..\scripts\driver_update.bat`. The value is substituted into the script text before the shell runs it. Fix: use the runner-provided env var instead, `"%GITHUB_ACTION_PATH%\..\..\scripts\driver_update.bat"`, keeping it double-quoted.

Locations:

- `action.yml:11`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In action.yml (shell: cmd), replaced the inline ${{ github.action_path }} with the runner-provided env var, double-quoted: "%GITHUB_ACTION_PATH%\..\..\scripts\driver_update.bat". Invocation semantics otherwise unchanged. Note: the scripts directory lives outside this action dir (repo-level), as upstream expects.

