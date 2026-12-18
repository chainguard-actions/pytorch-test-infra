<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--pull-docker-image/v20261218-031306

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--pull-docker-image/v20261218-031306** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): in the 'Pull Docker image' step, the retry helper expands its arguments unquoted: `$*  || (sleep 1 && $*) || (sleep 2 && $*)`. It is called with values that come from the inputs: `retry login "${DOCKER_REGISTRY}"` and `retry docker pull "${DOCKER_IMAGE}"`. The callers quote these values, but the unquoted `$*` splits them again on whitespace and expands glob characters. A docker-image or docker-registry value that contains spaces therefore turns into extra arguments to docker or login, which is argument injection. Fix: use "$@" instead of $*.

Locations:

- `action.yml:30`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In the 'Pull Docker image' step of action.yml, the retry helper now runs its command with "$@" instead of $*. Each argument the callers quote stays a single argument, so a docker-image or docker-registry value can no longer be split on spaces or expanded as a glob into extra arguments to docker or login. Well-formed inputs produce the same calls as before. This was the only change; I did not run the action to test it.

