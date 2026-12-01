<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--calculate-docker-image/v20261201-041850

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--calculate-docker-image/v20261201-041850** was hardened automatically. 3 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Calculate docker image' writes values derived from untrusted inputs to $GITHUB_OUTPUT with no `printf '%s' ... | tr -d '\n\r'` sanitization first. The values come from inputs.docker-image-name, inputs.docker-registry, inputs.repo-name / github.event.repository.name and inputs.custom-tag-prefix, passed through the env vars DOCKER_IMAGE_NAME, DOCKER_REGISTRY, REPO_NAME and CUSTOM_TAG_PREFIX. Examples: `echo "docker-image=${DOCKER_IMAGE_NAME}" >> "${GITHUB_OUTPUT}"`, `echo "docker-tag=${DOCKER_TAG}" >> "${GITHUB_OUTPUT}"`, `echo "docker-image=${DOCKER_REGISTRY}/${REPO_NAME}/${DOCKER_IMAGE_NAME}:${DOCKER_TAG}" >> "${GITHUB_OUTPUT}"`, `echo "custom-tag-prefix=${CUSTOM_TAG_PREFIX}" >> "${GITHUB_OUTPUT}"`. A value containing a newline can inject extra step outputs.

Locations:

- `action.yml:92`
- `action.yml:102`
- `action.yml:103`
- `action.yml:115`
- `action.yml:116`
- `action.yml:117`

### script-injection (severity: high)

Rule (b): the 'Build docker image' step's bash script (the nick-fields/retry `command:` input, which runs as a bash script) expands workflow-controlled env vars without quotes. `IMAGE_NAME=$(echo ${DOCKER_IMAGE#"${DOCKER_REGISTRY}/${REPO_NAME}/"} | awk ...)` expands DOCKER_IMAGE, which comes from step outputs built from inputs, unquoted. `${DOCKER_BUILD_SCRIPT} "${IMAGE_NAME}..." -t "${DOCKER_IMAGE}"` expands inputs.docker-build-script unquoted. Both should be double-quoted.

Locations:

- `action.yml:246`
- `action.yml:248`

### unpinned-uses (severity: high)

action.yml has a `uses:` reference pinned to a tag instead of a full 40-character commit SHA: `uses: nick-fields/retry@v3.0.0`.

Locations:

- `action.yml:234`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, script-injection, unpinned-uses

**Notes:**

Fixed all three findings in action.yml:
- github-env-injection: added a sanitize() helper (printf '%s' | tr -d '\n\r') to the 'Calculate docker image' step. Each value is cleaned into its own SAFE_* variable before being written to $GITHUB_OUTPUT. The sanitize calls only wrap variables, never command substitutions, so a failing command still stops the step. Comparisons and other logic still use the original values.
- script-injection: in the 'Build docker image' retry command, quoted the parameter expansion inside the echo. Also quoted "${DOCKER_BUILD_SCRIPT}" when it is invoked. The input is documented as a script path (default ./build.sh), so quoting doesn't change normal behaviour, but a value with extra arguments in it would no longer be split.
- unpinned-uses: pinned nick-fields/retry to 7152eba30c6575329ac0576536151aca5a72780e # v3.0.0.

### Iteration 2

**Fixes applied:** script-injection

**Notes:**

Replaced unquoted $* with "$@" in both retry() helpers (Check if image should be built, Login to ECR steps) so DOCKER_REGISTRY is passed as a single, non-globbed argument.

