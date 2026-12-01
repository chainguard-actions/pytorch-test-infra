<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--export-matrix-variables/v20261130-221525

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--export-matrix-variables/v20261130-221525** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): the 'Export variables' step expands the env var TARGET_OS without double quotes. TARGET_OS comes from inputs.target-os, which the calling workflow controls. Offending lines: `if [[ ${TARGET_OS} != "linux" ]]; then` and `if [[ ${TARGET_OS} == 'windows' ]]; then`. Fix: write "${TARGET_OS}".

Locations:

- `action.yml:33`
- `action.yml:39`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Double-quoted ${TARGET_OS} in both [[ ]] tests in the 'Export variables' step of action.yml. The input already reaches the step through env:, and the string comparison works the same as before. ${ADD_QUOTES_AROUND_VAR} is still unquoted, as upstream had it. It only ever holds a fixed string or nothing, and quoting it would pass an empty argument to the script when it is empty.

