<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--calculate-docker-image/v20261130-235633

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--calculate-docker-image/v20261130-235633** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Calculate docker image' writes values taken from workflow inputs to $GITHUB_OUTPUT without first stripping newlines with printf '%s' ... | tr -d '\n\r'. The values are DOCKER_IMAGE_NAME (inputs.docker-image-name), CUSTOM_TAG_PREFIX (inputs.custom-tag-prefix, or the part of the image name after ':'), DOCKER_REGISTRY (inputs.docker-registry), REPO_NAME (inputs.repo-name or github.event.repository.name) and DOCKER_TAG, which is built from them. The writes include: echo "docker-image=${DOCKER_IMAGE_NAME}" >> "${GITHUB_OUTPUT}", echo "docker-tag=${DOCKER_TAG}" >> "${GITHUB_OUTPUT}", echo "docker-image=${DOCKER_REGISTRY}/${REPO_NAME}/${DOCKER_IMAGE_NAME}:${DOCKER_TAG}" >> "${GITHUB_OUTPUT}" and echo "custom-tag-prefix=${CUSTOM_TAG_PREFIX}" >> "${GITHUB_OUTPUT}". A newline in any of these values lets an attacker add extra step outputs, such as a forged docker-image.

Locations:

- `action.yml:92`
- `action.yml:102`
- `action.yml:103`
- `action.yml:115`
- `action.yml:116`
- `action.yml:117`

### script-injection (severity: high)

Rule (b), step 'Check if image should be built': the retry helper expands its arguments unquoted, `$*  || (sleep 1 && $*) || (sleep 2 && $*)`, and is called as `retry login "${DOCKER_REGISTRY}"`. DOCKER_REGISTRY comes from inputs.docker-registry. The unquoted $* splits the value on whitespace and expands globs. Use "$@" instead.

Locations:

- `action.yml:141`

### script-injection (severity: high)

Rule (b), step 'Login to ECR': same problem. The retry helper expands its arguments unquoted, `$*  || (sleep 1 && $*) || (sleep 2 && $*)`, and is called as `retry login "${DOCKER_REGISTRY}"`, with DOCKER_REGISTRY taken from inputs.docker-registry. The value is split on whitespace and globs are expanded. Use "$@" instead.

Locations:

- `action.yml:212`

### unpinned-uses (severity: high)

A composite step in action.yml references an action by tag instead of a full 40-character commit SHA: `uses: nick-fields/retry@v3.0.0`.

Locations:

- `action.yml:234`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, script-injection, unpinned-uses

**Notes:**

I fixed all three finding types in action.yml. Nothing was run or tested.

- **github-env-injection:** I added a `sanitize()` helper (`printf '%s' "$1" | tr -d '\n\r'`) to the 'Calculate docker image' step. Every docker-image, docker-tag and custom-tag-prefix value now goes through it into a variable before being written to $GITHUB_OUTPUT. Because the input is a plain variable and not another command's output, a failing command can't be hidden behind sanitize's exit status.
- **script-injection:** In the retry helper of both the 'Check if image should be built' and 'Login to ECR' steps, I changed the unquoted `$*` to `"$@"`. The registry value is now passed as one argument and is no longer split on spaces or expanded as a glob pattern.
- **unpinned-uses:** I pinned `nick-fields/retry@v3.0.0` to its commit, `7152eba30c6575329ac0576536151aca5a72780e # v3.0.0`.

