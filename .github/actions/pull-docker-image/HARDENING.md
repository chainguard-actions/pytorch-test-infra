<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--pull-docker-image/v20261130-201607

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--pull-docker-image/v20261130-201607** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b), unquoted shell expansion of untrusted data. The `retry` helper in the 'Pull Docker image' step expands its arguments unquoted: `$*  || (sleep 1 && $*) || (sleep 2 && $*)`. It is called as `retry login "${DOCKER_REGISTRY}"` and `retry docker pull "${DOCKER_IMAGE}"`, and both values come from inputs (inputs.docker-registry and inputs.docker-image). The call sites quote them, but `$*` undoes that: the values are split on whitespace and glob characters are expanded. A crafted input can therefore pass extra arguments or options to `docker pull` and `docker login`. Fix: use "$@" instead of $*, e.g. `"$@" || (sleep 1 && "$@") || (sleep 2 && "$@")`.

Locations:

- `action.yml:30`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In action.yml, the retry helper now runs its arguments with "$@" instead of unquoted $*. The docker-registry and docker-image inputs therefore reach docker login and docker pull as single arguments, with no word splitting or glob expansion. Callers pass only single-value arguments, so behavior is otherwise unchanged. Nothing was run to test this.

