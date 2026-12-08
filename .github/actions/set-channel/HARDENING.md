<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--set-channel/v20261208-132919

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--set-channel/v20261208-132919** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): in step 'Set CHANNEL for tagged pushes', the workflow-controlled env var GITHUB_REF_NAME (the tag name, which whoever pushes the tag picks) is expanded without double quotes: `if [[ ${GITHUB_REF_NAME} = *-rc[0-9]* ]]; then`. Bash does not split or glob the left side of [[ ]], so the real risk here is small. The check still requires every expansion of workflow-controllable data to be double-quoted. Quoting it does not change behaviour: `if [[ "${GITHUB_REF_NAME}" = *-rc[0-9]* ]]; then`.

Locations:

- `action.yml:15`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Added double quotes around ${GITHUB_REF_NAME} in the [[ ]] test in the 'Set CHANNEL for tagged pushes' step. The glob on the right side is still unquoted, so it still matches the same way.

