<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--calculate-docker-image/v20261223-191820

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--calculate-docker-image/v20261223-191820** was hardened automatically. 5 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Calculate docker image' writes values taken from inputs (DOCKER_IMAGE_NAME from inputs.docker-image-name, REPO_NAME from inputs.repo-name or github.event.repository.name, DOCKER_REGISTRY from inputs.docker-registry, CUSTOM_TAG_PREFIX from inputs.custom-tag-prefix or parsed from the image name, and DOCKER_TAG, which is derived from them) to $GITHUB_OUTPUT. None of these values go through the `printf '%s' ... | tr -d '\n\r'` step first. Example: `echo "docker-image=${DOCKER_IMAGE_NAME}" >> "${GITHUB_OUTPUT}"`. A value containing a newline can add extra output entries.

Locations:

- `action.yml:92`
- `action.yml:102`
- `action.yml:103`
- `action.yml:115`
- `action.yml:116`
- `action.yml:117`

### script-injection (severity: high)

Rule (b): in step 'Check if image should be built', the helper `retry () { $*  || (sleep 1 && $*) || (sleep 2 && $*) }` expands `$*` unquoted. It is called as `retry login "${DOCKER_REGISTRY}"`, so the value from inputs.docker-registry gets word-split and glob-expanded again. Use "$@" instead.

Locations:

- `action.yml:141`

### script-injection (severity: high)

Rule (b): in step 'Login to ECR', the same `retry () { $*  || (sleep 1 && $*) || (sleep 2 && $*) }` helper expands `$*` unquoted, and inputs.docker-registry (DOCKER_REGISTRY) goes through it. Use "$@" instead.

Locations:

- `action.yml:212`

### script-injection (severity: high)

Rule (b): in step 'Build docker image', the shell script passed to nick-fields/retry `command:` expands workflow-controlled data unquoted. Line 246 has `IMAGE_NAME=$(echo ${DOCKER_IMAGE#"${DOCKER_REGISTRY}/${REPO_NAME}/"} | ...)`, where DOCKER_IMAGE is a step output built from inputs. Line 248 has `${DOCKER_BUILD_SCRIPT} ...`, where the value from inputs.docker-build-script is expanded unquoted.

Locations:

- `action.yml:246`
- `action.yml:248`

### unpinned-uses (severity: high)

A composite step references an action by tag, not by a full commit SHA: `uses: nick-fields/retry@v3.0.0`.

Locations:

- `action.yml:234`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, script-injection, unpinned-uses

**Notes:**

I fixed all five findings in action.yml. Nothing was run or tested.

- **Output injection:** In the 'Calculate docker image' step, every value written to $GITHUB_OUTPUT (docker-image, docker-tag, custom-tag-prefix) is now passed through printf '%s' ... | tr -d '\n\r' and saved in a SAFE_* variable before it is written.
- **retry helper (two steps):** In 'Check if image should be built' and 'Login to ECR', the helper now uses "$@" instead of the unquoted $*.
- **Build docker image:** The IMAGE_NAME line now uses a quoted printf instead of an unquoted echo. DOCKER_BUILD_SCRIPT is now quoted when it runs. The first step already checks that this input is a single file path, so quoting it doesn't change how a valid value behaves.
- **Pinning:** nick-fields/retry is now pinned to 7152eba30c6575329ac0576536151aca5a72780e # v3.0.0.

