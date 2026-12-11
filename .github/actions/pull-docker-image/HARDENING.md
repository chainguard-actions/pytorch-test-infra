<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--pull-docker-image/v20261210-213405

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--pull-docker-image/v20261210-213405** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b) violation: the `retry` helper expands its arguments unquoted with `$*`: `$*  || (sleep 1 && $*) || (sleep 2 && $*)`. It is called as `retry login "${DOCKER_REGISTRY}"` and `retry docker pull "${DOCKER_IMAGE}"`, and both values come from workflow inputs (inputs.docker-registry and inputs.docker-image). Quoting them at the call site does not help, because `$*` splits them on whitespace again and expands globs. A value like `img --some-flag` therefore becomes extra arguments to docker/login (argument injection). Fix: use `"$@"` in all three places.

Locations:

- `action.yml:30`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In action.yml, the retry helper used `$*` in three places. I changed all three to "$@". Each argument now reaches the retried command as one word, so docker-image and docker-registry inputs can no longer be split on spaces or glob-expanded into extra arguments. Callers in this action always pass single values (a registry or an image name), so behaviour is otherwise unchanged. Not tested; the change was only checked by reading the file.

