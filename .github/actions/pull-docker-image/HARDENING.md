<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--pull-docker-image/v20261130-221525

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--pull-docker-image/v20261130-221525** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b), unquoted expansion of workflow-controlled data. In action.yml, the `retry` helper runs `$*  || (sleep 1 && $*) || (sleep 2 && $*)`, and `$*` is not quoted. It is called with values that come from inputs: `retry login "${DOCKER_REGISTRY}"` and `retry docker pull "${DOCKER_IMAGE}"`. Because `$*` is unquoted, the shell re-splits those values on whitespace and expands globs. The caller quoted them, but that quoting is lost inside the function. A crafted docker-image or docker-registry input could therefore add extra arguments or options to `docker pull` or `docker login`. Fix: change the body to `"$@" || (sleep 1 && "$@") || (sleep 2 && "$@")`.

Locations:

- `action.yml:30`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Replaced unquoted $* with "$@" in the retry helper in action.yml so the docker-image/docker-registry inputs stay as single arguments and are no longer re-split or globbed.

