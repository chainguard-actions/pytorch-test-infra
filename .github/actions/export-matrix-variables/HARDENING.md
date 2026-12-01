<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--export-matrix-variables/v20261130-235633

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--export-matrix-variables/v20261130-235633** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b) violation: the workflow-controlled env var TARGET_OS (set from ${{ inputs.target-os }}) is expanded without double quotes in the 'Export variables' step. Offending lines: `if [[ ${TARGET_OS} != "linux" ]]; then` and `if [[ ${TARGET_OS} == 'windows' ]]; then`. Fix: quote the expansion, i.e. "${TARGET_OS}". The same step also redirects output to the unquoted path `>> ${RUNNER_TEMP}/github_env_${GITHUB_RUN_ID}`. Composite actions inherit env from the calling workflow, so these values should be quoted too: "${RUNNER_TEMP}/github_env_${GITHUB_RUN_ID}".

Locations:

- `action.yml:33`
- `action.yml:39`
- `action.yml:45`
- `action.yml:49`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In action.yml, ${TARGET_OS} is now in double quotes in both [[ ]] tests, and the redirect target is now "${RUNNER_TEMP}/github_env_${GITHUB_RUN_ID}". I also changed the optional flag ADD_QUOTES_AROUND_VAR to ${ADD_QUOTES_AROUND_VAR:+"$ADD_QUOTES_AROUND_VAR"}, which wasn't in the finding. When the variable is empty no argument is passed, the same as the old unquoted form, so the script still gets the same arguments. Nothing was run to test the changes.

