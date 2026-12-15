<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--export-matrix-variables/v20261214-225716

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--export-matrix-variables/v20261214-225716** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): in the 'Export variables' step, the env var TARGET_OS comes from inputs.target-os, which the calling workflow controls, but it is expanded without double quotes: `if [[ ${TARGET_OS} != "linux" ]]; then` (line 33) and `if [[ ${TARGET_OS} == 'windows' ]]; then` (line 39). The redirect targets `>> ${RUNNER_TEMP}/github_env_${GITHUB_RUN_ID}` (lines 44 and 48) are also unquoted, and in a composite action these variables are inherited from the environment. Quote every expansion, e.g. `[[ "${TARGET_OS}" != "linux" ]]` and `>> "${RUNNER_TEMP}/github_env_${GITHUB_RUN_ID}"`.

Locations:

- `action.yml:33`
- `action.yml:39`
- `action.yml:44`
- `action.yml:48`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Quoted the TARGET_OS expansions in both [[ ]] tests and the two >> "${RUNNER_TEMP}/github_env_${GITHUB_RUN_ID}" redirect targets. Changed the optional ADD_QUOTES_AROUND_VAR flag to ${ADD_QUOTES_AROUND_VAR:+"$ADD_QUOTES_AROUND_VAR"}, so it is still left out when empty, as before. Not tested.

