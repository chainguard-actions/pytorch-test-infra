<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--pull-docker-image/v20261203-022143

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--pull-docker-image/v20261203-022143** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b), unquoted shell expansion of untrusted data. The helper `retry () { $*  || (sleep 1 && $*) || (sleep 2 && $*) }` expands its arguments with unquoted `$*`. It is called as `retry login "${DOCKER_REGISTRY}"` and `retry docker pull "${DOCKER_IMAGE}"`. Both values come from `inputs.docker-registry` and `inputs.docker-image`, which the calling workflow controls. The caller quotes them, but unquoted `$*` splits them on whitespace again and expands glob characters. An input such as `img --platform x` therefore turns into extra arguments for `docker pull` or `docker login`. This is not the exempt array-assignment form. Fix: use "$@", for example `"$@" || (sleep 1 && "$@") || (sleep 2 && "$@")`.

Locations:

- `action.yml:30`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In action.yml, the retry helper used unquoted $*, so a docker-image or docker-registry input containing spaces could split into extra arguments for docker pull or docker login. Changed it to "$@" so each argument reaches the command exactly as the caller passed it. Upstream always calls retry with a command name followed by one quoted value, so normal runs behave the same. Nothing was run or tested after the edit.

