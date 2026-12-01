<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--pull-docker-image/v20261201-041850

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--pull-docker-image/v20261201-041850** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b) violation, unquoted expansion of workflow-controlled data. The retry helper runs its arguments with the unquoted `$*`: `$*  || (sleep 1 && $*) || (sleep 2 && $*)`. It is called with `"${DOCKER_REGISTRY}"` and `"${DOCKER_IMAGE}"`, which come from inputs.docker-registry and inputs.docker-image. The callers quote these values, but `$*` splits them on whitespace and expands globs again. A crafted input could therefore add extra arguments or flags to `docker pull` or `docker login`. Fix: use `"$@"` instead of `$*`.

Locations:

- `action.yml:30`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In action.yml, the retry helper ran its arguments as an unquoted $*, which split them on whitespace and expanded globs a second time. It now uses "$@", so each argument reaches the command unchanged. The callers already quoted DOCKER_REGISTRY and DOCKER_IMAGE and passed inputs through env:, so nothing else changed. Nothing was run to test this.

