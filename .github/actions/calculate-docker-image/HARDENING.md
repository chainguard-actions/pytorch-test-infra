<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--calculate-docker-image/v20261203-165915

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--calculate-docker-image/v20261203-165915** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Calculate docker image' writes values taken from inputs (DOCKER_IMAGE_NAME from inputs.docker-image-name, DOCKER_REGISTRY, REPO_NAME, CUSTOM_TAG_PREFIX from inputs.custom-tag-prefix or parsed out of the image name, and DOCKER_TAG derived from them) to $GITHUB_OUTPUT. None of these values go through the sanitization step `printf '%s' ... | tr -d '\n\r'` first. A value containing a newline could inject extra outputs (e.g. skip or docker-image). Example: echo "docker-image=${DOCKER_IMAGE_NAME}" >> "${GITHUB_OUTPUT}"

Locations:

- `action.yml:92`
- `action.yml:102`
- `action.yml:103`
- `action.yml:115`
- `action.yml:116`
- `action.yml:117`

### script-injection (severity: high)

Rule (b): the retry helper in steps 'Check if image should be built' and 'Login to ECR' re-expands its arguments without quotes: `$*  || (sleep 1 && $*) || (sleep 2 && $*)`. It is called as `retry login "${DOCKER_REGISTRY}"`, and DOCKER_REGISTRY comes from inputs.docker-registry, so the unquoted $* splits the workflow-controlled value on whitespace and expands globs. Use "$@" instead.

Locations:

- `action.yml:141`
- `action.yml:212`

### script-injection (severity: high)

Rule (b): in step 'Build docker image', the nick-fields/retry command is a bash script that expands workflow-controlled data without quotes: `IMAGE_NAME=$(echo ${DOCKER_IMAGE#"${DOCKER_REGISTRY}/${REPO_NAME}/"} | awk ...)`. DOCKER_IMAGE is a step output derived from inputs.docker-image-name and the outer expansion is not double-quoted. The line `${DOCKER_BUILD_SCRIPT} "${IMAGE_NAME}..."` also runs inputs.docker-build-script unquoted. Quote these expansions.

Locations:

- `action.yml:246`
- `action.yml:248`

### unpinned-uses (severity: high)

A composite step pins an action to a tag instead of a 40-character commit SHA: `uses: nick-fields/retry@v3.0.0`.

Locations:

- `action.yml:234`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, script-injection, unpinned-uses

**Notes:**

I fixed all four findings in action.yml.

- **github-env-injection:** I added a `set_output` helper to the 'Calculate docker image' step. It removes newlines from a value with `printf '%s' | tr -d '\n\r'` before writing it to $GITHUB_OUTPUT. Every write of docker-image, docker-tag and custom-tag-prefix now goes through it. The fixed `skip=` writes are unchanged.
- **script-injection (retry helper):** In 'Check if image should be built' and 'Login to ECR', the retry helper now uses "$@" instead of $*.
- **script-injection (Build docker image):** The IMAGE_NAME expansion is now double-quoted and passed through printf. "${DOCKER_BUILD_SCRIPT}" is quoted too, so the input is treated as a single script path, which is how the input is described.
- **unpinned-uses:** nick-fields/retry is pinned to 7152eba30c6575329ac0576536151aca5a72780e (v3.0.0).

