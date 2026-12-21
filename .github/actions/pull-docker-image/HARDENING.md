<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--pull-docker-image/v20261218-182821

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--pull-docker-image/v20261218-182821** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b), unquoted expansion of workflow-controlled data. The retry helper runs `$*  || (sleep 1 && $*) || (sleep 2 && $*)` with `$*` unquoted. It is called as `retry login "${DOCKER_REGISTRY}"` and `retry docker pull "${DOCKER_IMAGE}"`, so the values of inputs.docker-registry and inputs.docker-image get split on whitespace and glob-expanded again inside retry. The quoting at the call sites does not survive this. A value such as 'img --flag' or one containing glob characters would add extra arguments to docker or aws commands, or change them. Fix: use "$@" instead of $*.

Locations:

- `action.yml:30`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Changed the retry helper in action.yml from unquoted $* to "$@". Arguments now keep the boundaries set by the quoted call sites, so docker-registry and docker-image are no longer word-split or glob-expanded again.

