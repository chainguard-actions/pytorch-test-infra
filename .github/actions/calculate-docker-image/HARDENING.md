<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--calculate-docker-image/v20261130-221525

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--calculate-docker-image/v20261130-221525** was hardened automatically. 5 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Calculate docker image' writes values taken from workflow inputs to $GITHUB_OUTPUT without first running them through `printf '%s' ... | tr -d '\n\r'`. The values are DOCKER_IMAGE_NAME (inputs.docker-image-name), DOCKER_TAG (parsed from the image name or built from the custom-tag-prefix input), REPO_NAME (inputs.repo-name / github.event.repository.name), DOCKER_REGISTRY (inputs.docker-registry) and CUSTOM_TAG_PREFIX (inputs.custom-tag-prefix). The writes include `echo "docker-image=${DOCKER_IMAGE_NAME}" >> "${GITHUB_OUTPUT}"`, `echo "docker-tag=${DOCKER_TAG}" >> ...`, `echo "docker-image=${DOCKER_REGISTRY}/${REPO_NAME}/${DOCKER_IMAGE_NAME}:${DOCKER_TAG}" >> ...` and `echo "custom-tag-prefix=${CUSTOM_TAG_PREFIX}" >> ...`. A value containing a newline can add extra output keys.

Locations:

- `action.yml:92`
- `action.yml:102`
- `action.yml:103`
- `action.yml:115`
- `action.yml:116`
- `action.yml:117`

### script-injection (severity: high)

Rule (b): step 'Check if image should be built' defines `retry () { $*  || (sleep 1 && $*) || (sleep 2 && $*) }` and calls it as `retry login "${DOCKER_REGISTRY}"`. The unquoted `$*` splits and glob-expands DOCKER_REGISTRY again, and that value comes from inputs.docker-registry. Use "$@" instead.

Locations:

- `action.yml:141`

### script-injection (severity: high)

Rule (b): step 'Login to ECR' has the same `retry () { $*  || (sleep 1 && $*) || (sleep 2 && $*) }` helper. The unquoted `$*` splits and glob-expands DOCKER_REGISTRY again, and that value comes from inputs.docker-registry. Use "$@" instead.

Locations:

- `action.yml:212`

### script-injection (severity: high)

Rule (b): step 'Build docker image' runs a bash script through nick-fields/retry `command:`. That script expands step-output data unquoted: `IMAGE_NAME=$(echo ${DOCKER_IMAGE#"${DOCKER_REGISTRY}/${REPO_NAME}/"} | awk ...)`. DOCKER_IMAGE comes from steps.calculate-image.outputs.docker-image and should be double-quoted.

Locations:

- `action.yml:246`

### unpinned-uses (severity: high)

A composite step in action.yml references an action by version tag instead of a full 40-character commit SHA: `uses: nick-fields/retry@v3.0.0`.

Locations:

- `action.yml:234`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, script-injection, unpinned-uses

**Notes:**

Each value written to GITHUB_OUTPUT in 'Calculate docker image' now goes through printf '%s' | tr -d '\n\r' first. This covers docker-image, docker-tag and custom-tag-prefix. The two retry helpers now use "$@" instead of an unquoted $*, so the registry value stays one argument. In the 'Build docker image' retry command, the DOCKER_IMAGE prefix-strip is now double-quoted. nick-fields/retry is pinned to 7152eba30c6575329ac0576536151aca5a72780e (v3.0.0). Nothing was run, so these changes are untested. I left one upstream line alone: the unquoted ${DOCKER_BUILD_SCRIPT} call. It isn't among these findings and it is a single script path.

