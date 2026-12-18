<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--export-matrix-variables/v20261218-031306

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--export-matrix-variables/v20261218-031306** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b) violation: in the 'Export variables' step, the env var TARGET_OS (which comes from inputs.target-os) is expanded without quotes in the conditionals `if [[ ${TARGET_OS} != "linux" ]]; then` (line 33) and `if [[ ${TARGET_OS} == 'windows' ]]; then` (line 39). Fix: quote it as "${TARGET_OS}". The redirect targets `>> ${RUNNER_TEMP}/github_env_${GITHUB_RUN_ID}` (lines 44 and 48) are also unquoted. They should be quoted too for consistency, since in a composite action, inherited env vars count as workflow-controlled.

Locations:

- `action.yml:33`
- `action.yml:39`
- `action.yml:44`
- `action.yml:48`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In action.yml, the two TARGET_OS checks now use "${TARGET_OS}" in quotes, and the redirect targets are now written as "${RUNNER_TEMP}/github_env_${GITHUB_RUN_ID}". The optional --add-quotes-around-value flag is now expanded as ${ADD_QUOTES_AROUND_VAR:+"$ADD_QUOTES_AROUND_VAR"}, so the script gets no extra argument when the flag is empty. This matches upstream's behaviour. Nothing was run or tested after the edit.

