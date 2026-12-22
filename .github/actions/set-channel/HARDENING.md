<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--set-channel/v20261221-213042

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--set-channel/v20261221-213042** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): an unquoted shell variable in step 'Set CHANNEL for tagged pushes' expands ref-derived data: `if [[ ${GITHUB_REF_NAME} = *-rc[0-9]* ]]; then`. The value comes from the pushed tag name, so it is controllable. Inside [[ ]] the shell does not word-split the left side, so the practical risk is low. The check still requires every expansion of workflow-controllable data to be double-quoted. Fix: change it to `[[ "${GITHUB_REF_NAME}" = *-rc[0-9]* ]]` and leave the pattern on the right unquoted so matching still works.

Locations:

- `action.yml:15`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Double-quoted ${GITHUB_REF_NAME} on the left side of the [[ ]] test in the 'Set CHANNEL for tagged pushes' step. The glob pattern on the right is still unquoted, so the RC-suffix match works as before.

