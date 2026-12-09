<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--calculate-docker-image/v20261208-223425

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--calculate-docker-image/v20261208-223425** was hardened automatically. 3 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Calculate docker image' (id: calculate-image) writes values taken from inputs (DOCKER_IMAGE_NAME from inputs.docker-image-name, DOCKER_REGISTRY from inputs.docker-registry, REPO_NAME from inputs.repo-name/github.event.repository.name, CUSTOM_TAG_PREFIX from inputs.custom-tag-prefix) to $GITHUB_OUTPUT without first running them through printf '%s' ... | tr -d '\n\r'. Examples: `echo "docker-image=${DOCKER_IMAGE_NAME}" >> "${GITHUB_OUTPUT}"`, `echo "docker-image=${DOCKER_REGISTRY}/${REPO_NAME}/${DOCKER_IMAGE_NAME}:${DOCKER_TAG}" >> "${GITHUB_OUTPUT}"`, `echo "custom-tag-prefix=${CUSTOM_TAG_PREFIX}" >> "${GITHUB_OUTPUT}"`. A newline in any of these values can inject extra step outputs (e.g. skip, docker-image).

Locations:

- `action.yml:92`
- `action.yml:102`
- `action.yml:103`
- `action.yml:115`
- `action.yml:116`
- `action.yml:117`

### unpinned-uses (severity: high)

action.yml references an action by version tag instead of a full 40-character commit SHA: `uses: nick-fields/retry@v3.0.0`.

Locations:

- `action.yml:234`

### script-injection (severity: high)

Rule (b): in the 'Build docker image' step, bash runs the nick-fields/retry `command:` script, and that script expands workflow-controlled data without quotes: `IMAGE_NAME=$(echo ${DOCKER_IMAGE#"${DOCKER_REGISTRY}/${REPO_NAME}/"} | awk -F '[:,]' '{print $1}')`. DOCKER_IMAGE is a step output derived from inputs.docker-image-name. The expansion should be double-quoted, e.g. echo "${DOCKER_IMAGE#...}".

Locations:

- `action.yml:246`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, unpinned-uses, script-injection

**Notes:**

Added a sanitize() helper (printf '%s' | tr -d '\n\r') to the calculate-image step. Every input-derived value (docker-image, docker-tag, custom-tag-prefix) now goes through it, stored in a SAFE_* variable, before it is written to GITHUB_OUTPUT. Pinned nick-fields/retry to 7152eba30c6575329ac0576536151aca5a72780e (v3.0.0). Double-quoted the DOCKER_IMAGE prefix-strip expansion in the retry command.

### Iteration 2

**Fixes applied:** script-injection

**Notes:**

Both steps that define the `retry` helper ('Check if image should be built' and 'Login to ECR') now use `"$@"` instead of the unquoted `$*` (both edits are in action.yml). The registry value from `inputs.docker-registry` now reaches `login` as one argument, so it is no longer split on spaces or expanded as a file pattern. The retry behaviour is otherwise unchanged. I made no other changes and ran no tests.

