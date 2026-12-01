<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--export-matrix-variables/v20261130-201607

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--export-matrix-variables/v20261130-201607** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b) violation: the env var TARGET_OS comes from inputs.target-os, which the calling workflow controls. It is expanded without double quotes in shell tests: `if [[ ${TARGET_OS} != "linux" ]]; then` (line 33) and `if [[ ${TARGET_OS} == 'windows' ]]; then` (line 39). Quote it as "${TARGET_OS}".

Locations:

- `action.yml:33`
- `action.yml:39`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Quoted ${TARGET_OS} in both [[ ]] tests in action.yml (lines 33 and 39). Behavior is unchanged: the left-hand side of [[ ]] is never word-split or globbed, and the right-hand sides are already literal strings. ${ADD_QUOTES_AROUND_VAR} is left unquoted as upstream wrote it. It only ever holds an empty string or a fixed flag the script sets itself, never workflow input, and leaving it unquoted means an empty value adds no argument at all.

