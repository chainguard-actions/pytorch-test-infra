<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--calculate-docker-image/v20261208-132919

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--calculate-docker-image/v20261208-132919** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

The 'Calculate docker image' step writes input-derived values to $GITHUB_OUTPUT without first running them through printf '%s' ... | tr -d '\n\r'. These are DOCKER_IMAGE_NAME (from inputs.docker-image-name), DOCKER_TAG (extracted from DOCKER_IMAGE_NAME or built from CUSTOM_TAG_PREFIX), DOCKER_REGISTRY, REPO_NAME and CUSTOM_TAG_PREFIX. Examples: `echo "docker-image=${DOCKER_IMAGE_NAME}" >> "${GITHUB_OUTPUT}"`, `echo "docker-tag=${DOCKER_TAG}" >> "${GITHUB_OUTPUT}"`, `echo "docker-image=${DOCKER_REGISTRY}/${REPO_NAME}/${DOCKER_IMAGE_NAME}:${DOCKER_TAG}" >> "${GITHUB_OUTPUT}"` and `echo "custom-tag-prefix=${CUSTOM_TAG_PREFIX}" >> "${GITHUB_OUTPUT}"`. A value containing a newline can inject extra step outputs, which later steps use in commands.

Locations:

- `action.yml:92`
- `action.yml:102`
- `action.yml:103`
- `action.yml:115`
- `action.yml:116`
- `action.yml:117`

### script-injection (severity: high)

Rule (b): workflow-controlled data is expanded without quotes. (1) In the 'Check if image should be built' and 'Login to ECR' steps, the retry helper `retry () { $*  || (sleep 1 && $*) || (sleep 2 && $*) }` expands its arguments with an unquoted $*, so DOCKER_REGISTRY (from inputs.docker-registry), passed as `retry login "${DOCKER_REGISTRY}"`, is re-split and glob-expanded. Use "$@" instead. (2) The 'Build docker image' step's shell command (run by nick-fields/retry) has `IMAGE_NAME=$(echo ${DOCKER_IMAGE#"${DOCKER_REGISTRY}/${REPO_NAME}/"} | ...)`, where DOCKER_IMAGE is a step output derived from inputs, and runs `${DOCKER_BUILD_SCRIPT} ...` unquoted, where DOCKER_BUILD_SCRIPT comes from inputs.docker-build-script.

Locations:

- `action.yml:140`
- `action.yml:211`
- `action.yml:245`
- `action.yml:247`

### unpinned-uses (severity: high)

A composite step in action.yml uses an action pinned to a mutable tag instead of a 40-character commit SHA: `uses: nick-fields/retry@v3.0.0`.

Locations:

- `action.yml:233`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, script-injection, unpinned-uses

**Notes:**

Changes are all in action.yml.

- **github-env-injection:** Added a `sanitize()` helper (`printf '%s' "$1" | tr -d '\n\r'`). Every docker-image, docker-tag and custom-tag-prefix value now goes through it before being written to `$GITHUB_OUTPUT`. These values are plain inputs, not command output, so no command's exit status gets hidden.
- **script-injection:** In both retry helpers, the unquoted `$*` is now `"$@"`. In the build command, the `DOCKER_IMAGE` expansion passed to echo is now quoted, and `${DOCKER_BUILD_SCRIPT}` is now `"${DOCKER_BUILD_SCRIPT}"`. The first step already requires that value to be an existing file path (`-f "${DOCKER_BUILD_DIR}/${DOCKER_BUILD_SCRIPT}"`), so the default `./build.sh` runs as before. If someone passes a script followed by extra words, it will no longer be split into separate arguments.
- **unpinned-uses:** `nick-fields/retry@v3.0.0` is now pinned to commit `7152eba30c6575329ac0576536151aca5a72780e`, with `# v3.0.0` kept as a comment. The SHA was resolved with lookup_action_sha.

Nothing was run to test these changes.

