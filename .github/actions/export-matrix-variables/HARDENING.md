<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--export-matrix-variables/v20261219-021841

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--export-matrix-variables/v20261219-021841** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b) violation in the 'Export variables' step. TARGET_OS comes from inputs.target-os, but it is expanded without double quotes in two shell tests: line 33 `if [[ ${TARGET_OS} != "linux" ]]; then` and line 39 `if [[ ${TARGET_OS} == 'windows' ]]; then`. Fix: quote it as "${TARGET_OS}". Separately, the redirect targets `>> ${RUNNER_TEMP}/github_env_${GITHUB_RUN_ID}` on lines 45 and 49 are also unquoted. Quote those too.

Locations:

- `action.yml:33`
- `action.yml:39`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

I fixed the script-injection finding in action.yml ('Export variables' step). Nothing was tested or re-run.

- Added double quotes around ${TARGET_OS} in both [[ ]] tests.
- Quoted both redirect targets: "${RUNNER_TEMP}/github_env_${GITHUB_RUN_ID}".
- Also changed ${ADD_QUOTES_AROUND_VAR}, which the finding did not mention, to ${ADD_QUOTES_AROUND_VAR:+"$ADD_QUOTES_AROUND_VAR"}. Upstream left it unquoted on purpose so the optional flag disappears when empty. The new form still drops it when empty and quotes it when set, so the script receives the same arguments as before.

