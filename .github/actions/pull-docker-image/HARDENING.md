<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--pull-docker-image/v20261219-021841

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--pull-docker-image/v20261219-021841** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): the retry helper `$*  || (sleep 1 && $*) || (sleep 2 && $*)` expands its arguments unquoted. It is called as `retry login "${DOCKER_REGISTRY}"` and `retry docker pull "${DOCKER_IMAGE}"`, and both values come from inputs.docker-registry and inputs.docker-image. Because `$*` is unquoted, the shell splits those values on whitespace and expands globs, so an input such as `img --some-flag` passes extra arguments to docker or aws. To fix, use "$@" instead of $*.

Locations:

- `action.yml:30`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In action.yml, the retry helper used unquoted $* to run its arguments. I changed it to "$@", so the docker-registry and docker-image values now reach login and docker pull as single arguments. The shell no longer splits them on spaces or expands globs. Both callers already passed one quoted value each, so the change doesn't affect how valid inputs behave. Nothing was run to test it.

