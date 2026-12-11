<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--set-channel/v20261211-003156

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--set-channel/v20261211-003156** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): the composite run step 'Set CHANNEL for tagged pushes' expands the env var GITHUB_REF_NAME without quotes: `if [[ ${GITHUB_REF_NAME} = *-rc[0-9]* ]]; then`. Anyone who can push a tag controls the ref name. Bash does not split words inside [[ ]], so this is very hard to exploit, but the check requires every expansion of workflow-controllable data to be double-quoted. Fix: `if [[ "${GITHUB_REF_NAME}" = *-rc[0-9]* ]]; then`. Leave the right-hand pattern unquoted so the glob still matches.

Locations:

- `action.yml:15`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Put double quotes around ${GITHUB_REF_NAME} inside the [[ ]] test in the 'Set CHANNEL for tagged pushes' step. The right-hand pattern is still unquoted, so the *-rc[0-9]* glob match works as before.

