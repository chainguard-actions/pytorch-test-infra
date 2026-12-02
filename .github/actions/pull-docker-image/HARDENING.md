<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--pull-docker-image/v20261201-180602

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--pull-docker-image/v20261201-180602** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): unquoted expansion of workflow-controlled data. The retry helper runs its arguments as `$*  || (sleep 1 && $*) || (sleep 2 && $*)`. It is called as `retry login "${DOCKER_REGISTRY}"` and `retry docker pull "${DOCKER_IMAGE}"`, and both values come from inputs (inputs.docker-registry, inputs.docker-image). Quoting at the call site is undone because the unquoted $* splits each value on whitespace and expands globs again before running it. This does not run ';', '|' or $(...) from the value, but an input containing spaces could add extra arguments to `login` or `docker pull`. Fix: replace `$*` with `"$@"` in all three places.

Locations:

- `action.yml:30`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In action.yml, the retry helper ran its arguments as an unquoted $*. I changed all three uses to "$@" so each argument (the registry and the image name) is passed exactly as one word. Spaces in an input no longer turn into extra arguments to login or docker pull, and wildcard characters are no longer expanded against filenames. The retry logic is otherwise unchanged. I haven't run the action to test this.

