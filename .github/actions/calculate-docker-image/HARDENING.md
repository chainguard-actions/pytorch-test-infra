<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--calculate-docker-image/v20261218-031306

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--calculate-docker-image/v20261218-031306** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Calculate docker image' writes values that come from inputs (DOCKER_IMAGE_NAME from inputs.docker-image-name, DOCKER_REGISTRY, REPO_NAME from inputs.repo-name/github.event.repository.name, CUSTOM_TAG_PREFIX from inputs.custom-tag-prefix or parsed out of the image name, and DOCKER_TAG built from these) to $GITHUB_OUTPUT without first stripping newlines with printf '%s' ... | tr -d '\n\r'. Example: echo "docker-image=${DOCKER_IMAGE_NAME}" >> "${GITHUB_OUTPUT}". A value containing a newline can add arbitrary outputs such as skip or docker-image.

Locations:

- `action.yml:92`
- `action.yml:102`
- `action.yml:103`
- `action.yml:115`
- `action.yml:116`
- `action.yml:117`

### unpinned-uses (severity: high)

action.yml references an action by a mutable tag instead of a 40-character commit SHA: 'uses: nick-fields/retry@v3.0.0'.

Locations:

- `action.yml:234`

### script-injection (severity: high)

Rule (b): the 'Build docker image' step's shell command expands workflow-controlled env vars without quotes: 'IMAGE_NAME=$(echo ${DOCKER_IMAGE#"${DOCKER_REGISTRY}/${REPO_NAME}/"} | awk ...)' (DOCKER_IMAGE comes from a step output derived from inputs). On line 248, '${DOCKER_BUILD_SCRIPT} ...' runs inputs.docker-build-script unquoted, so the value is split into words and glob-expanded.

Locations:

- `action.yml:246`
- `action.yml:248`

### script-injection (severity: high)

Rule (b): the retry() helper in the 'Check if image should be built' and 'Login to ECR' steps runs '$*  || (sleep 1 && $*) || (sleep 2 && $*)' and is called as 'retry login "${DOCKER_REGISTRY}"'. The unquoted $* re-splits and glob-expands DOCKER_REGISTRY (from inputs.docker-registry), so the quoting at the call site does not help. Use "$@" instead.

Locations:

- `action.yml:141`
- `action.yml:212`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, unpinned-uses, script-injection

**Notes:**

I fixed all four findings in action.yml. None of the changes have been run.

- **github-env-injection:** The 'Calculate docker image' step now has a small sanitize() helper (printf '%s' | tr -d '\n\r'). Each value is saved to a SAFE_* variable on its own line, then written to $GITHUB_OUTPUT. That covers docker-image, docker-tag and custom-tag-prefix.
- **unpinned-uses:** nick-fields/retry is now pinned to its full commit SHA: @7152eba30c6575329ac0576536151aca5a72780e # v3.0.0.
- **script-injection (retry helper):** In both retry() helpers, the unquoted $* is now "$@". The registry value now reaches the login function as one argument and is no longer split or glob-expanded.
- **script-injection (Build docker image step):** DOCKER_IMAGE is now quoted: printf '%s\n' "${DOCKER_IMAGE#...}" | awk. The build script is now run as "${DOCKER_BUILD_SCRIPT}".

Quoting the build script changes behaviour in one case. A docker-build-script value with spaces (for example `bash build.sh`) will no longer run. The input is meant to be a single file path, and the action's first step already checks it with `-f`, so normal callers aren't affected.

