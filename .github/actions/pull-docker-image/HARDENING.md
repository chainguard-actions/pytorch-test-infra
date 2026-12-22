<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--pull-docker-image/v20261221-213042

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--pull-docker-image/v20261221-213042** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): the retry helper expands its positional parameters unquoted: `$*  || (sleep 1 && $*) || (sleep 2 && $*)`. These parameters carry workflow-controlled data, namely DOCKER_REGISTRY (from inputs.docker-registry) and DOCKER_IMAGE (from inputs.docker-image), for example in `retry docker pull "${DOCKER_IMAGE}"`. Quoting them at the call site doesn't help, because `$*` splits the values again on whitespace and expands globs. An input with spaces can therefore add extra arguments or options to docker/aws. Fix: use "$@" instead of $*.

Locations:

- `action.yml:30`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Changed the retry helper in action.yml to use "$@" instead of unquoted $*, so the registry and image values are passed through as single arguments with no word splitting or globbing.

