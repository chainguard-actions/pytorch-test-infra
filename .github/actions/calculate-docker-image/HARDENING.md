<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--calculate-docker-image/v20261215-021312

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--calculate-docker-image/v20261215-021312** was hardened automatically. 3 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Calculate docker image' writes values taken from inputs (DOCKER_IMAGE_NAME from inputs.docker-image-name, DOCKER_REGISTRY from inputs.docker-registry, REPO_NAME from inputs.repo-name/github.event.repository.name, CUSTOM_TAG_PREFIX from inputs.custom-tag-prefix, and DOCKER_TAG built from them) straight to $GITHUB_OUTPUT. There is no printf '%s' ... | tr -d '\n\r' step first. An input containing a newline can add extra outputs or overwrite existing ones. Examples: `echo "docker-image=${DOCKER_IMAGE_NAME}" >> "${GITHUB_OUTPUT}"`, `echo "docker-image=${DOCKER_REGISTRY}/${REPO_NAME}/${DOCKER_IMAGE_NAME}:${DOCKER_TAG}" >> "${GITHUB_OUTPUT}"`, `echo "custom-tag-prefix=${CUSTOM_TAG_PREFIX}" >> "${GITHUB_OUTPUT}"`.

Locations:

- `action.yml:92`
- `action.yml:102`
- `action.yml:103`
- `action.yml:115`
- `action.yml:116`
- `action.yml:117`

### unpinned-uses (severity: high)

action.yml points to a composite step by a mutable version tag instead of a full 40-character commit SHA: `uses: nick-fields/retry@v3.0.0`.

Locations:

- `action.yml:234`

### script-injection (severity: high)

Rule (b): in the 'Build docker image' step, the nick-fields/retry `command:` script is run by bash. It expands the workflow-controlled DOCKER_IMAGE (a step output built from inputs) without quotes: `IMAGE_NAME=$(echo ${DOCKER_IMAGE#"${DOCKER_REGISTRY}/${REPO_NAME}/"} | awk -F '[:,]' '{print $1}')`. The expansion should be double-quoted.

Locations:

- `action.yml:246`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, unpinned-uses, script-injection

**Notes:**

Added a set_output helper to the 'Calculate docker image' step. It strips \n and \r from each value with printf '%s' | tr -d '\n\r' and then writes key=value to $GITHUB_OUTPUT. All six writes built from inputs now go through it. Pinned nick-fields/retry to 7152eba30c6575329ac0576536151aca5a72780e (# v3.0.0). In the retry command, put double quotes around the ${DOCKER_IMAGE#...} expansion. Nothing has been run or tested; the changes are only edits to action.yml.

### Iteration 2

**Fixes applied:** script-injection

**Notes:**

I fixed all three script-injection findings in action.yml. I haven't run the action.

1. **retry helper (2 places):** Both copies of the `retry` function now use `"$@"` in all three places instead of `$*`. One copy is in 'Check if image should be built' and the other is in 'Login to ECR'. The registry value is no longer split into words or glob-expanded a second time.
2. **Build docker image:** In the retry `command`, `${DOCKER_BUILD_SCRIPT}` is now quoted as `"${DOCKER_BUILD_SCRIPT}"`. This input is a single script path, not a list of words: the first step only continues if `${DOCKER_BUILD_DIR}/${DOCKER_BUILD_SCRIPT}` exists as a file. So quoting it keeps the default `./build.sh` and any other single path working as before.

Nothing else in the file changed.

