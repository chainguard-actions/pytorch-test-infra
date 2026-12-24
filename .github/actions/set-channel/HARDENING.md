<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--set-channel/v20261223-191820

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--set-channel/v20261223-191820** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): an unquoted shell variable expansion of workflow-controlled data in the 'Set CHANNEL for tagged pushes' step: `if [[ ${GITHUB_REF_NAME} = *-rc[0-9]* ]]; then`. GITHUB_REF_NAME is the tag name, which whoever pushes the tag chooses. Inside [[ ]] the left side is not word-split, so the real risk is small. The check still requires every expansion of workflow-controlled data to be double-quoted. Fix: write `[[ "${GITHUB_REF_NAME}" = *-rc[0-9]* ]]` and keep the pattern on the right unquoted.

Locations:

- `action.yml:15`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Added double quotes around ${GITHUB_REF_NAME} in the [[ ]] test in action.yml. The -rc[0-9]* glob pattern on the right is still unquoted, so the match works the same as before.

