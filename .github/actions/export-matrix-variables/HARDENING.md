<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--export-matrix-variables/v20261203-165915

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--export-matrix-variables/v20261203-165915** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): TARGET_OS comes from the workflow input inputs.target-os but is expanded without double quotes in shell tests: `if [[ ${TARGET_OS} != "linux" ]]; then` (line 33) and `if [[ ${TARGET_OS} == 'windows' ]]; then` (line 39). Quote them as "${TARGET_OS}". In the same step, the inherited variables RUNNER_TEMP and GITHUB_RUN_ID are also unquoted in the redirection targets `>> ${RUNNER_TEMP}/github_env_${GITHUB_RUN_ID}` (lines 44 and 48). Quote these too: "${RUNNER_TEMP}/github_env_${GITHUB_RUN_ID}".

Locations:

- `action.yml:33`
- `action.yml:39`
- `action.yml:44`
- `action.yml:48`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Quoted ${TARGET_OS} in both [[ ]] tests and quoted the redirection targets "${RUNNER_TEMP}/github_env_${GITHUB_RUN_ID}" in both branches. ${ADD_QUOTES_AROUND_VAR} intentionally left unquoted: it is an internally-set constant (empty or a single flag), and quoting it would pass an empty argument to the script.

