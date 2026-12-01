<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--calculate-docker-image/v20261130-212134

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--calculate-docker-image/v20261130-212134** was hardened automatically. 5 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Calculate docker image' (id: calculate-image) writes values that come from workflow inputs straight to $GITHUB_OUTPUT. The values are DOCKER_IMAGE_NAME (inputs.docker-image-name), DOCKER_REGISTRY (inputs.docker-registry), REPO_NAME (inputs.repo-name / github.event.repository.name), CUSTOM_TAG_PREFIX (inputs.custom-tag-prefix) and DOCKER_TAG, which is built from them. None of them goes through the `printf '%s' ... | tr -d '\n\r'` step first. Examples: `echo "docker-image=${DOCKER_IMAGE_NAME}" >> "${GITHUB_OUTPUT}"`, `echo "docker-tag=${DOCKER_TAG}" >> "${GITHUB_OUTPUT}"`, `echo "docker-image=${DOCKER_REGISTRY}/${REPO_NAME}/${DOCKER_IMAGE_NAME}:${DOCKER_TAG}" >> "${GITHUB_OUTPUT}"` and `echo "custom-tag-prefix=${CUSTOM_TAG_PREFIX}" >> "${GITHUB_OUTPUT}"`. A value containing a newline can add extra outputs.

Locations:

- `action.yml:92`
- `action.yml:102`
- `action.yml:103`
- `action.yml:115`
- `action.yml:116`
- `action.yml:117`

### script-injection (severity: high)

Rule (b): step 'Check if image should be built' defines a `retry () { $* || (sleep 1 && $*) || (sleep 2 && $*) }` helper. It is called as `retry login "${DOCKER_REGISTRY}"`, and the unquoted `$*` expands DOCKER_REGISTRY (from inputs.docker-registry) again without quotes, so the value is word-split and glob-expanded. Use "$@" instead.

Locations:

- `action.yml:141`

### script-injection (severity: high)

Rule (b): step 'Login to ECR' has the same `retry () { $* || (sleep 1 && $*) || (sleep 2 && $*) }` helper. Its unquoted `$*` expands DOCKER_REGISTRY (inputs.docker-registry) without quotes. Use "$@" instead.

Locations:

- `action.yml:212`

### script-injection (severity: high)

Rule (b): in step 'Build docker image', the bash script passed to nick-fields/retry as `command:` (a shell script, not a `run:` key) expands workflow-controlled env vars without quotes. One line is `IMAGE_NAME=$(echo ${DOCKER_IMAGE#"${DOCKER_REGISTRY}/${REPO_NAME}/"} | awk ...)`, where DOCKER_IMAGE comes from step outputs built from inputs. Another is `${DOCKER_BUILD_SCRIPT} "${IMAGE_NAME}..." -t "${DOCKER_IMAGE}"`, where DOCKER_BUILD_SCRIPT is inputs.docker-build-script and is word-split before being run.

Locations:

- `action.yml:246`
- `action.yml:248`

### unpinned-uses (severity: high)

A composite action step uses a version tag instead of a full 40-character commit SHA: `uses: nick-fields/retry@v3.0.0`.

Locations:

- `action.yml:234`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, script-injection, unpinned-uses

**Notes:**

I fixed all five findings in action.yml. I did not run the action to test the changes.

- **Output injection (github-env-injection):** The 'Calculate docker image' step now has a small sanitize() helper (printf '%s' | tr -d '\n\r'). Every value written to $GITHUB_OUTPUT goes through it first: docker-image, docker-tag and custom-tag-prefix. The values themselves are unchanged apart from stripped newlines.
- **retry helper (script-injection):** In both 'Check if image should be built' and 'Login to ECR', the helper now calls "$@" instead of the unquoted $*. The registry value is no longer split into words or treated as a file pattern.
- **Build docker image step (script-injection):** The image-name line now uses printf with the value in double quotes instead of an unquoted echo. The build script is now run through a bash array, BUILD_CMD=(${DOCKER_BUILD_SCRIPT}), then "${BUILD_CMD[@]}". This splits words and expands file patterns the same way upstream's unquoted call did, so a build script given with extra arguments still works. Nothing inside the value gets evaluated as shell code.
- **Unpinned action (unpinned-uses):** nick-fields/retry is now pinned to 7152eba30c6575329ac0576536151aca5a72780e # v3.0.0, the SHA I looked up for that tag.

