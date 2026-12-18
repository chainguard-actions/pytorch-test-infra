<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--export-matrix-variables/v20261215-213929

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--export-matrix-variables/v20261215-213929** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b) violation: the env var TARGET_OS comes from inputs.target-os, which the calling workflow controls, and it is expanded without double quotes in the 'Export variables' step. Offending lines: `if [[ ${TARGET_OS} != "linux" ]]; then` and `if [[ ${TARGET_OS} == 'windows' ]]; then`. Fix: quote the variable, e.g. `[[ "${TARGET_OS}" != "linux" ]]`.

Locations:

- `action.yml:33`
- `action.yml:39`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Put double quotes around ${TARGET_OS} in both [[ ]] checks in action.yml (lines 33 and 39). I also quoted the ${RUNNER_TEMP}/github_env_${GITHUB_RUN_ID} redirect targets, which wasn't required by the finding. I left ${ADD_QUOTES_AROUND_VAR} unquoted on purpose: the script sets it to either empty or a fixed flag, and leaving it bare means the argument disappears when it's empty, as upstream intended. No other changes; nothing was run or tested.

