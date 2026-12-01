<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--set-channel/v20261130-235633

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--set-channel/v20261130-235633** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): in the step 'Set CHANNEL for tagged pushes', the run: block expands the ref name without double quotes: `if [[ ${GITHUB_REF_NAME} = *-rc[0-9]* ]]; then`. The ref/tag name can be set by whoever pushes the ref. Bash does not split words or expand globs on the left side of [[ ]], so this cannot run injected commands. It still breaks the rule that untrusted expansions must be double-quoted. Fix: `[[ "${GITHUB_REF_NAME}" = *-rc[0-9]* ]]`.

Locations:

- `action.yml:15`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Double-quoted ${GITHUB_REF_NAME} on the left side of the [[ ]] RC-suffix test in action.yml. Behavior is unchanged: the right-hand pattern is still unquoted, so glob matching still works.

