<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--export-matrix-variables/v20261210-213405

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--export-matrix-variables/v20261210-213405** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): the env var TARGET_OS (from inputs.target-os) is expanded without double quotes in the composite run block: `if [[ ${TARGET_OS} != "linux" ]]; then` (line 33) and `if [[ ${TARGET_OS} == 'windows' ]]; then` (line 39). Quote it as "${TARGET_OS}". The redirect targets ${RUNNER_TEMP}/github_env_${GITHUB_RUN_ID} (lines 44, 48) are also unquoted and should be quoted for hygiene.

Locations:

- `action.yml:33`
- `action.yml:39`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In action.yml: added double quotes around ${TARGET_OS} in both [[ ]] comparisons and around the ${RUNNER_TEMP}/github_env_${GITHUB_RUN_ID} redirect targets. Changed the optional flag ${ADD_QUOTES_AROUND_VAR} to ${ADD_QUOTES_AROUND_VAR:+"$ADD_QUOTES_AROUND_VAR"}. It still drops out when empty, so the script gets the same arguments as before. The step works the same way it did before.

