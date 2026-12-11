<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--pull-docker-image/v20261211-003156

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--pull-docker-image/v20261211-003156** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): the `retry` helper expands its arguments unquoted with `$*  || (sleep 1 && $*) || (sleep 2 && $*)`. It is called as `retry login "${DOCKER_REGISTRY}"` and `retry docker pull "${DOCKER_IMAGE}"`, and both values come from inputs (inputs.docker-registry and inputs.docker-image). The quoting at the call site is lost when `$*` expands. The shell then splits the values on whitespace and expands globs, so a crafted input can add extra arguments or flags to `docker login` or `docker pull`. Fix: use `"$@"`, e.g. `"$@" || (sleep 1 && "$@") || (sleep 2 && "$@")`.

Locations:

- `action.yml:30`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In action.yml, the retry helper now runs its arguments as "$@" instead of an unquoted $*. Each argument keeps its quoting, so the docker-registry and docker-image inputs can no longer be split into extra words or expanded as globs. The two call sites (login and docker pull) pass a single fixed command plus one quoted value, so the action behaves the same for normal inputs. No tests were run.

