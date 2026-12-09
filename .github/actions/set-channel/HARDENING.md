<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--set-channel/v20261208-223425

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--set-channel/v20261208-223425** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): an unquoted shell variable holds data the workflow controls. In the step 'Set CHANNEL for tagged pushes', the line `if [[ ${GITHUB_REF_NAME} = *-rc[0-9]* ]]; then` expands GITHUB_REF_NAME without quotes. The tag or branch name comes from whoever pushed it. Bash does not word-split inside [[ ]], so the real risk is small, but the check requires double quotes: `[[ "${GITHUB_REF_NAME}" = *-rc[0-9]* ]]`. Leave the right-hand pattern unquoted so glob matching still works.

Locations:

- `action.yml:15`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Put double quotes around ${GITHUB_REF_NAME} in the [[ ]] test in the 'Set CHANNEL for tagged pushes' step (action.yml line 15). The right-hand *-rc[0-9]* pattern is still unquoted, so the glob match works the same as before. No other changes were needed, and nothing was run to test it.

