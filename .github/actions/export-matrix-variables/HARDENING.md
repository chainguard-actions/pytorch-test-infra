<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--export-matrix-variables/v20261203-172100

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--export-matrix-variables/v20261203-172100** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b) violation. The 'Export variables' step expands TARGET_OS without double quotes. TARGET_OS is set from inputs.target-os, which the calling workflow controls. Offending lines: `if [[ ${TARGET_OS} != "linux" ]]; then` and `if [[ ${TARGET_OS} == 'windows' ]]; then`. Fix: quote it as "${TARGET_OS}". The output redirect paths `>> ${RUNNER_TEMP}/github_env_${GITHUB_RUN_ID}` are also unquoted and should be double-quoted. ADD_QUOTES_AROUND_VAR is set to a fixed value inside the script, so it is not untrusted.

Locations:

- `action.yml:33`
- `action.yml:39`
- `action.yml:45`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In the 'Export variables' step of action.yml, I put double quotes around ${TARGET_OS} in both [[ ]] tests, and around both '>> ${RUNNER_TEMP}/github_env_${GITHUB_RUN_ID}' redirect paths. I also changed ${ADD_QUOTES_AROUND_VAR} to ${ADD_QUOTES_AROUND_VAR:+"$ADD_QUOTES_AROUND_VAR"}, so the flag stays quoted when set and passes no argument when empty, as before. Nothing has been run or tested.

