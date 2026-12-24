<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--pull-docker-image/v20261223-191820

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--pull-docker-image/v20261223-191820** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): unquoted expansion of workflow-controlled data. In the 'Pull Docker image' step, the retry helper runs its arguments with unquoted `$*`: `$*  || (sleep 1 && $*) || (sleep 2 && $*)`. It is called as `retry login "${DOCKER_REGISTRY}"` and `retry docker pull "${DOCKER_IMAGE}"`, and both values come from inputs (inputs.docker-registry, inputs.docker-image). Quoting them at the call site does not help, because `$*` re-splits the values on whitespace and expands globs. A crafted input can therefore inject extra arguments into `docker pull` or `login`. Fix: use "$@" instead of $*.

Locations:

- `action.yml:30`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Changed the retry helper in action.yml so it runs "$@" instead of the unquoted $*. Each argument now stays as one word, so the docker-registry and docker-image inputs can't be split on spaces or glob-expanded into extra arguments for login or docker pull. Nothing else in the step changed.

