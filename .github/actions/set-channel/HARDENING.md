<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--set-channel/v20261130-221525

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--set-channel/v20261130-221525** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b) violation, unquoted expansion of workflow-controlled data: in the 'Set CHANNEL for tagged pushes' step, the line `if [[ ${GITHUB_REF_NAME} = *-rc[0-9]* ]]; then` expands GITHUB_REF_NAME without double quotes. The value is the tag name, which whoever pushes the tag controls, and a composite action inherits its env from the calling workflow. Bash does not word-split or glob-expand the left side of [[ ]], so the real risk is small. The check still requires every such expansion to be quoted. Fix: `if [[ "${GITHUB_REF_NAME}" = *-rc[0-9]* ]]; then`, keeping the right-hand pattern unquoted so it still matches as a pattern.

Locations:

- `action.yml:15`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Quoted ${GITHUB_REF_NAME} on the left side of the [[ ]] test in the 'Set CHANNEL for tagged pushes' step. The right-hand pattern is still unquoted, so glob matching works the same as before.

