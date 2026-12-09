<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--calculate-docker-image/v20261208-194157

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--calculate-docker-image/v20261208-194157** was hardened automatically. 3 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Calculate docker image' writes values taken from inputs (inputs.docker-image-name, inputs.docker-registry, inputs.repo-name / github.event.repository.name, inputs.custom-tag-prefix) to $GITHUB_OUTPUT through env vars, and none of them go through the `printf '%s' ... | tr -d '\n\r'` sanitization step first. Examples: `echo "docker-image=${DOCKER_IMAGE_NAME}" >> "${GITHUB_OUTPUT}"`, `echo "docker-tag=${DOCKER_TAG}"` (DOCKER_TAG comes from DOCKER_IMAGE_NAME or CUSTOM_TAG_PREFIX), `echo "docker-image=${DOCKER_REGISTRY}/${REPO_NAME}/${DOCKER_IMAGE_NAME}:${DOCKER_TAG}"` and `echo "custom-tag-prefix=${CUSTOM_TAG_PREFIX}"`. A newline inside any of these values would inject extra step outputs.

Locations:

- `action.yml:92`
- `action.yml:102`
- `action.yml:103`
- `action.yml:115`
- `action.yml:116`
- `action.yml:117`

### unpinned-uses (severity: high)

The composite action step uses a version tag instead of a full 40-character commit SHA: `uses: nick-fields/retry@v3.0.0`.

Locations:

- `action.yml:234`

### script-injection (severity: high)

Rule (b): the 'Build docker image' step runs a shell script through the nick-fields/retry `command:` input, and that script expands workflow-controlled env vars without quotes. Line 246: `IMAGE_NAME=$(echo ${DOCKER_IMAGE#"${DOCKER_REGISTRY}/${REPO_NAME}/"} | awk ...)` (the expansion of DOCKER_IMAGE, which comes from step outputs and inputs, is unquoted). Line 248: `${DOCKER_BUILD_SCRIPT} "${IMAGE_NAME}..." -t "${DOCKER_IMAGE}"` (inputs.docker-build-script is expanded unquoted, so it is word-split and glob-expanded).

Locations:

- `action.yml:246`
- `action.yml:248`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, unpinned-uses, script-injection

**Notes:**

Added a sanitize() helper (printf '%s' | tr -d '\n\r') to the 'Calculate docker image' step, and every value written to GITHUB_OUTPUT that comes from an input (docker-image, docker-tag, custom-tag-prefix) now goes through it first. Each value is sanitized from a variable that is already set, so no failing command's exit status gets hidden. Pinned nick-fields/retry to its v3.0.0 commit, 7152eba30c6575329ac0576536151aca5a72780e. In the retry command, DOCKER_IMAGE is now quoted where the prefix is stripped, and the build script runs as a quoted single path, "${DOCKER_BUILD_SCRIPT}". The input is documented as one script path (default ./build.sh), so this assumes nobody passes extra arguments inside it. No tests were run on these changes.

### Iteration 2

**Fixes applied:** script-injection

**Notes:**

I changed the retry helper in the 'Check if image should be built' and 'Login to ECR' steps of action.yml. It used to expand its arguments unquoted ($*); it now uses "$@", so the docker-registry input reaches login as a single argument and is never split into words or glob-expanded. Retry behaviour is unchanged. Nothing was run to test this.

