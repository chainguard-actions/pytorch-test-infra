<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--export-matrix-variables/v20261221-213042

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--export-matrix-variables/v20261221-213042** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b) violation: the env var TARGET_OS comes from inputs.target-os, which the caller controls, and the script expands it without double quotes. Offending lines: `if [[ ${TARGET_OS} != "linux" ]]; then` and `if [[ ${TARGET_OS} == 'windows' ]]; then`. Quote it as "${TARGET_OS}". The same script also expands ${RUNNER_TEMP}/github_env_${GITHUB_RUN_ID} unquoted in the output redirections; these should be quoted too.

Locations:

- `action.yml:33`
- `action.yml:39`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In action.yml, ${TARGET_OS} is now in double quotes in both [[ ]] tests. The ${RUNNER_TEMP}/github_env_${GITHUB_RUN_ID} redirect targets are quoted too. The optional flag ${ADD_QUOTES_AROUND_VAR} now uses ${VAR:+"$VAR"}, which passes it as one quoted argument when it's set and drops it when it's empty. The script behaves the same as upstream's. Nothing was run to test the change.

