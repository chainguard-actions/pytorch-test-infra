<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--export-matrix-variables/v20261215-021312

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--export-matrix-variables/v20261215-021312** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b) violation: the TARGET_OS env var comes from `inputs.target-os`, which the calling workflow controls, but it is expanded without quotes in `if [[ ${TARGET_OS} != "linux" ]]; then` (line 32) and `if [[ ${TARGET_OS} == 'windows' ]]; then` (line 38). Bash does not split words inside [[ ]], so this is lower risk than other unquoted expansions, but the right-hand side of these tests is still matched as a pattern. The check requires the quoted form "${TARGET_OS}". The output redirect targets `>> ${RUNNER_TEMP}/github_env_${GITHUB_RUN_ID}` on lines 44 and 48 are also unquoted. Those values come from the environment the composite action inherits from the caller, so they should be quoted too.

Locations:

- `action.yml:32`
- `action.yml:38`
- `action.yml:44`
- `action.yml:48`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Fixed the script-injection finding in action.yml: (1) both [[ ]] tests now quote "${TARGET_OS}", which also stops the value being matched as a pattern. (2) Both output redirects now quote the target: "${RUNNER_TEMP}/github_env_${GITHUB_RUN_ID}". (3) Also changed something the finding didn't list: the optional flag ${ADD_QUOTES_AROUND_VAR} is now ${ADD_QUOTES_AROUND_VAR:+"$ADD_QUOTES_AROUND_VAR"}. It is still dropped when empty, as upstream intended, and quoted when set. The step is otherwise unchanged. I haven't run the action to test it.

