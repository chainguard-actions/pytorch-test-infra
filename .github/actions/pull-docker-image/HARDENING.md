<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--pull-docker-image/v20261208-223425

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--pull-docker-image/v20261208-223425** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): the helper `retry () { $*  || (sleep 1 && $*) || (sleep 2 && $*) }` expands its arguments unquoted. It is called as `retry login "${DOCKER_REGISTRY}"` and `retry docker pull "${DOCKER_IMAGE}"`, and both values come straight from inputs (inputs.docker-registry and inputs.docker-image). The caller quotes them, but the unquoted `$*` splits them on whitespace and expands globs again, so a crafted input can add extra arguments or flags to `docker pull` or `docker login`. It cannot run `;`, `|` or `$(...)` from the value. Fix: use "$@" in place of $* in all three places.

Locations:

- `action.yml:30`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Changed the retry helper in action.yml to use "$@" instead of unquoted $* in all three places. The docker-registry and docker-image values now stay as single arguments to docker login and docker pull, so they are no longer split on spaces or expanded as globs. Nothing else changed. The edit has not been run or tested.

