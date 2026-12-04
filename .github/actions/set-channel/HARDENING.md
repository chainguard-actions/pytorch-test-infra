<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--set-channel/v20261203-165915

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--set-channel/v20261203-165915** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b), unquoted shell variable expansion: step 'Set CHANNEL for tagged pushes' expands GITHUB_REF_NAME without quotes in `if [[ ${GITHUB_REF_NAME} = *-rc[0-9]* ]]; then`. GITHUB_REF_NAME holds the tag or branch name, and whoever pushes the ref chooses that name. Inside `[[ ]]` the left-hand side is not word-split or glob-expanded, so the real risk is low. The check still requires double quotes. Fix: `[[ "${GITHUB_REF_NAME}" = *-rc[0-9]* ]]`. Leave the right-hand pattern unquoted so it still works as a glob.

Locations:

- `action.yml:15`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Added double quotes around ${GITHUB_REF_NAME} in the [[ ]] test in action.yml. The glob pattern on the right side is still unquoted, so it keeps working as a pattern match.

