<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--export-matrix-variables/v20261203-022143

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--export-matrix-variables/v20261203-022143** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): the env var TARGET_OS comes from inputs.target-os, which the calling workflow controls, but it is expanded without quotes in the 'Export variables' step: line 33 `if [[ ${TARGET_OS} != "linux" ]]; then` and line 39 `if [[ ${TARGET_OS} == 'windows' ]]; then`. Bash does not word-split inside [[ ]], so the real risk is low. The check still requires every expansion of workflow-controlled data to be double-quoted, so use "${TARGET_OS}". The output redirect `>> ${RUNNER_TEMP}/github_env_${GITHUB_RUN_ID}` (lines 44 and 48) is also unquoted. Those values come from the runner, but they should be quoted too.

Locations:

- `action.yml:33`
- `action.yml:39`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Fixed the script-injection finding in action.yml. Both `[[ ]]` tests now use "${TARGET_OS}" in double quotes. The `>> ${RUNNER_TEMP}/github_env_${GITHUB_RUN_ID}` redirects (lines 44 and 48) are quoted too. I also changed the optional flag ADD_QUOTES_AROUND_VAR to ${ADD_QUOTES_AROUND_VAR:+"$ADD_QUOTES_AROUND_VAR"}, which the finding didn't ask for: the flag is still left out when the value is empty, and is passed as one quoted argument when it's set. The rest of the step's behaviour is unchanged. Nothing was run or tested.

