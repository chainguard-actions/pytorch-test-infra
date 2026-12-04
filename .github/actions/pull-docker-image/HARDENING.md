<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--pull-docker-image/v20261203-165915

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--pull-docker-image/v20261203-165915** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): the retry() helper expands its arguments unquoted with `$*  || (sleep 1 && $*) || (sleep 2 && $*)`. It is called as `retry docker pull "${DOCKER_IMAGE}"` and `retry login "${DOCKER_REGISTRY}"`, so the double quotes at the call site do nothing: the workflow-controlled inputs docker-image and docker-registry are split on whitespace and glob-expanded again inside retry. An input value containing spaces can add extra arguments or options to `docker pull` / `docker login`. Fix: use "$@" instead of $*, e.g. `"$@" || (sleep 1 && "$@") || (sleep 2 && "$@")`.

Locations:

- `action.yml:30`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Changed the retry() helper in action.yml to expand its arguments as "$@" instead of unquoted $*. Each argument now reaches the command exactly as passed in, so docker-image and docker-registry are no longer split on spaces or expanded as globs. Every caller passes a command name followed by one quoted value, so nothing else changes. Nothing was run to test this; the fix is the one the finding itself suggested.

