<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--export-matrix-variables/v20261130-212134

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--export-matrix-variables/v20261130-212134** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b) violated: the env var TARGET_OS comes from inputs.target-os, which the calling workflow controls, and it is expanded without double quotes in the 'Export variables' step: `if [[ ${TARGET_OS} != "linux" ]]; then` and `if [[ ${TARGET_OS} == 'windows' ]]; then`. Quote both expansions ("${TARGET_OS}"). Also quote the ${RUNNER_TEMP}/github_env_${GITHUB_RUN_ID} redirection target.

Locations:

- `action.yml:33`
- `action.yml:39`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In action.yml I put double quotes around both ${TARGET_OS} expansions and around the ${RUNNER_TEMP}/github_env_${GITHUB_RUN_ID} redirect targets. I also changed ${ADD_QUOTES_AROUND_VAR} to ${ADD_QUOTES_AROUND_VAR:+"$ADD_QUOTES_AROUND_VAR"}, so the flag is still left out completely when it's empty and the argument list matches upstream. Nothing else changed in how the step behaves. I haven't run the action to test this.

