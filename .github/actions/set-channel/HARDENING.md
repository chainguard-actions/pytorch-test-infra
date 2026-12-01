<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--set-channel/v20261201-041850

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--set-channel/v20261201-041850** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): the step 'Set CHANNEL for tagged pushes' expands the workflow-controlled env var GITHUB_REF_NAME (the tag name) without double quotes: `if [[ ${GITHUB_REF_NAME} = *-rc[0-9]* ]]; then`. Inside [[ ]] the left side is not word-split or glob-expanded, so this is not exploitable in practice. The check still requires every expansion of workflow-controlled data to be quoted. Fix: `if [[ "${GITHUB_REF_NAME}" = *-rc[0-9]* ]]; then`. Keep the right side unquoted so it still works as a pattern.

Locations:

- `action.yml:15`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Put double quotes around ${GITHUB_REF_NAME} in the [[ ]] test in action.yml (step 'Set CHANNEL for tagged pushes'). The right side, *-rc[0-9]*, is still unquoted, so it is still matched as a pattern. The quotes don't change how the test behaves. Nothing was run to test it.

