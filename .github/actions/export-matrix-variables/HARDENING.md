<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--export-matrix-variables/v20261201-180602

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--export-matrix-variables/v20261201-180602** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b) violation: the env var TARGET_OS comes from inputs.target-os, which the calling workflow controls, and it is expanded without quotes in two lines: `if [[ ${TARGET_OS} != "linux" ]]; then` and `if [[ ${TARGET_OS} == 'windows' ]]; then`. Inside [[ ]] bash does not split words, so the real risk is small. The check still requires every expansion of workflow-controlled data to be double-quoted. Change both to "${TARGET_OS}".

Locations:

- `action.yml:34`
- `action.yml:40`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In action.yml, the two [[ ]] tests now quote the variable as "${TARGET_OS}". Inside [[ ]] bash does not split or glob words, so the step behaves the same as before. I left ${ADD_QUOTES_AROUND_VAR} unquoted on purpose: the script sets it to either an empty string or a fixed flag, so the workflow cannot control it, and quoting it would pass an empty argument when it is empty. I didn't run the action after the change.

