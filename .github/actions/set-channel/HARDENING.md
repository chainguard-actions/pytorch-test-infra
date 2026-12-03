<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--set-channel/v20261203-022143

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--set-channel/v20261203-022143** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): in the step 'Set CHANNEL for tagged pushes', the workflow-controlled env var GITHUB_REF_NAME (the tag name, which whoever pushes the tag chooses) is expanded without double quotes: `if [[ ${GITHUB_REF_NAME} = *-rc[0-9]* ]]; then`. Bash does not split or glob the left side of `[[ ]]`, so this probably cannot be exploited. It still breaks the rule that every expansion of workflow-controlled data must be double-quoted. Fix: `[[ "${GITHUB_REF_NAME}" = *-rc[0-9]* ]]`. This change does not alter how the pattern matches.

Locations:

- `action.yml:15`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Quoted ${GITHUB_REF_NAME} on the left side of the [[ ]] test in the 'Set CHANNEL for tagged pushes' step. The unquoted pattern on the right still matches the same way.

