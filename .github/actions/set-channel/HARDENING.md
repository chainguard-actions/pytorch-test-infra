<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--set-channel/v20261215-021312

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--set-channel/v20261215-021312** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): the step 'Set CHANNEL for tagged pushes' expands the workflow-controlled variable GITHUB_REF_NAME without quotes: `if [[ ${GITHUB_REF_NAME} = *-rc[0-9]* ]]; then`. The value is the tag name, which whoever pushes the tag controls. Bash does not split words or expand globs on the left side of [[ ]], so this cannot be exploited in practice. It still breaks the rule that every expansion must be double-quoted. Fix: `[[ "${GITHUB_REF_NAME}" = *-rc[0-9]* ]]`. Keep the right-hand pattern unquoted so it still matches as a pattern.

Locations:

- `action.yml:15`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Added double quotes around ${GITHUB_REF_NAME} on the left side of the [[ ]] test in action.yml. The right-hand pattern stays unquoted, so it still matches as a pattern.

