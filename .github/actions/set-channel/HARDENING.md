<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--set-channel/v20261215-213929

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--set-channel/v20261215-213929** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): the tag name in GITHUB_REF_NAME comes from github.ref_name and is expanded without double quotes in the 'Set CHANNEL for tagged pushes' step: `if [[ ${GITHUB_REF_NAME} = *-rc[0-9]* ]]; then`. Inside [[ ]] the shell does not split words or expand globs on the left-hand side, so the real risk is very low. The check still requires every expansion of workflow-controlled data to be quoted. Fix: change it to `[[ "${GITHUB_REF_NAME}" = *-rc[0-9]* ]]` and keep the right-hand pattern unquoted so it still matches as a glob.

Locations:

- `action.yml:15`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Quoted ${GITHUB_REF_NAME} on the left-hand side of the [[ ]] test in the 'Set CHANNEL for tagged pushes' step. The right-hand glob pattern is still unquoted, so it matches the same way as before.

