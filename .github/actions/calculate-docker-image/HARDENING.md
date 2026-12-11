<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--calculate-docker-image/v20261211-003156

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--calculate-docker-image/v20261211-003156** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Calculate docker image' writes values taken from inputs (DOCKER_IMAGE_NAME from inputs.docker-image-name, REPO_NAME from inputs.repo-name or github.event.repository.name, DOCKER_REGISTRY from inputs.docker-registry, CUSTOM_TAG_PREFIX from inputs.custom-tag-prefix) to $GITHUB_OUTPUT with no `printf '%s' ... | tr -d '\n\r'` step first. Examples: `echo "docker-image=${DOCKER_IMAGE_NAME}" >> "${GITHUB_OUTPUT}"` (lines 92, 103), `echo "docker-tag=${DOCKER_TAG}"` where DOCKER_TAG comes from the input (lines 102, 115), `echo "docker-image=${DOCKER_REGISTRY}/${REPO_NAME}/${DOCKER_IMAGE_NAME}:${DOCKER_TAG}"` (line 116), `echo "custom-tag-prefix=${CUSTOM_TAG_PREFIX}"` (line 117). A value containing a newline can add extra step outputs.

Locations:

- `action.yml:92`
- `action.yml:102`
- `action.yml:103`
- `action.yml:115`
- `action.yml:116`
- `action.yml:117`

### unpinned-uses (severity: high)

A composite step uses a version tag instead of a full 40-character commit SHA: `uses: nick-fields/retry@v3.0.0`.

Locations:

- `action.yml:234`

### script-injection (severity: high)

Rule (b): unquoted expansion of workflow-controlled data. The shell script passed as `command:` to nick-fields/retry in step 'Build docker image' runs under bash. In it, DOCKER_IMAGE (from a step output built from inputs) is expanded without quotes: `IMAGE_NAME=$(echo ${DOCKER_IMAGE#"${DOCKER_REGISTRY}/${REPO_NAME}/"} | awk -F '[:,]' '{print $1}')`. On the same script's build line, `${DOCKER_BUILD_SCRIPT} ...` (from inputs.docker-build-script) is also expanded without quotes.

Locations:

- `action.yml:246`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, unpinned-uses, script-injection

**Notes:**

All three findings are fixed in action.yml. Nothing has been run or tested.

- github-env-injection: added a `sanitize()` helper (`printf '%s' "$1" | tr -d '\n\r'`) to the 'Calculate docker image' step. Each value is now cleaned and stored in a SAFE_* variable before it is written to $GITHUB_OUTPUT (docker-image, docker-tag, custom-tag-prefix). The commands that produce these values are run separately, so a failing command still stops the step.
- unpinned-uses: pinned `nick-fields/retry` to commit 7152eba30c6575329ac0576536151aca5a72780e (# v3.0.0).
- script-injection: DOCKER_IMAGE is now quoted (`printf '%s\n' "${DOCKER_IMAGE#...}"`). Upstream ran DOCKER_BUILD_SCRIPT unquoted, so a value with spaces became several arguments. To keep that, it now goes into a bash array (`BUILD_CMD=(${DOCKER_BUILD_SCRIPT})`), which splits exactly as before, and runs as `"${BUILD_CMD[@]}"`. Nothing in the value is evaluated.
- One small side effect: upstream's unquoted echo squeezed runs of spaces inside DOCKER_IMAGE before awk read it, and the quoted version no longer does. Docker image names can't contain spaces, so this should never change the result.

