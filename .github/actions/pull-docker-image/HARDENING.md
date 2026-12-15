<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--pull-docker-image/v20261214-225716

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--pull-docker-image/v20261214-225716** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b) violation: the `retry` helper expands its arguments unquoted on the line `$*  || (sleep 1 && $*) || (sleep 2 && $*)`. Those arguments come from workflow-controlled inputs: `retry login "${DOCKER_REGISTRY}"` and `retry docker pull "${DOCKER_IMAGE}"`. So `inputs.docker-registry` and `inputs.docker-image` get split on whitespace and glob-expanded when the command runs. That undoes the quoting at the call site and lets a crafted input add extra arguments or options to `docker pull` / `docker login`. Fix: use `"$@"` instead of `$*`, i.e. `"$@" || (sleep 1 && "$@") || (sleep 2 && "$@")`.

Locations:

- `action.yml:30`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Replaced unquoted $* with "$@" in the retry helper in action.yml so docker-image/docker-registry inputs are passed as single arguments without word splitting or globbing.

