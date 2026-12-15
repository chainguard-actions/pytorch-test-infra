<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--pull-docker-image/v20261215-021312

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--pull-docker-image/v20261215-021312** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): the `retry` helper in the 'Pull Docker image' step expands its arguments with an unquoted `$*`: `$*  || (sleep 1 && $*) || (sleep 2 && $*)`. It is called as `retry login "${DOCKER_REGISTRY}"` and `retry docker pull "${DOCKER_IMAGE}"`, and both values come from `inputs.docker-registry` and `inputs.docker-image`. Quoting them at the call site doesn't help, because the unquoted `$*` inside the function splits the values on whitespace and expands glob characters again before running the command. Fix: use `"$@"` in place of each `$*`.

Locations:

- `action.yml:30`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In action.yml, the retry helper now uses "$@" in place of all three unquoted $* expansions. The registry and image values reach login and docker pull as single arguments, with no word splitting or glob expansion. The call sites already quoted their arguments correctly. No other changes.

