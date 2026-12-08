<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--export-matrix-variables/v20261208-132919

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--export-matrix-variables/v20261208-132919** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b) violation: the step 'Export variables' expands TARGET_OS without quotes. TARGET_OS comes from inputs.target-os, which the workflow controls. The offending lines are: `if [[ ${TARGET_OS} != "linux" ]]; then` and `if [[ ${TARGET_OS} == 'windows' ]]; then`. Quote them as "${TARGET_OS}". In the same step, the redirect targets `>> ${RUNNER_TEMP}/github_env_${GITHUB_RUN_ID}` use inherited env vars without quotes and should also be quoted.

Locations:

- `action.yml:33`
- `action.yml:39`
- `action.yml:44`
- `action.yml:48`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Quoted the TARGET_OS checks and the redirect targets in action.yml ("${RUNNER_TEMP}/github_env_${GITHUB_RUN_ID}"). ADD_QUOTES_AROUND_VAR is passed as ${ADD_QUOTES_AROUND_VAR:+"$ADD_QUOTES_AROUND_VAR"}. The script still gets the same arguments: none when the variable is empty, and one flag when it isn't. Nothing was run to test these edits.

