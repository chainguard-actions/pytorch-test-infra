<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--export-matrix-variables/v20261201-041850

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--export-matrix-variables/v20261201-041850** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): in the 'Export variables' step, the env var TARGET_OS (set from inputs.target-os) is expanded without quotes: `if [[ ${TARGET_OS} != "linux" ]]; then` and `if [[ ${TARGET_OS} == 'windows' ]]; then`. The redirect targets also use unquoted runner env vars: `>> ${RUNNER_TEMP}/github_env_${GITHUB_RUN_ID}`. Every expansion of workflow-controlled data must be double-quoted, e.g. "${TARGET_OS}" and "${RUNNER_TEMP}/github_env_${GITHUB_RUN_ID}".

Locations:

- `action.yml:32`
- `action.yml:38`
- `action.yml:44`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Put double quotes around ${TARGET_OS} in both [[ ]] tests and around the ${RUNNER_TEMP}/github_env_${GITHUB_RUN_ID} redirect targets. Changed the optional flag ${ADD_QUOTES_AROUND_VAR} to ${ADD_QUOTES_AROUND_VAR:+"$ADD_QUOTES_AROUND_VAR"}, so it is quoted when set and passes no argument when empty, as upstream did. The script does exactly what it did before.

