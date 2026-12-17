<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--calculate-docker-image/v20261217-001248

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--calculate-docker-image/v20261217-001248** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Calculate docker image' (id: calculate-image) writes values taken from workflow inputs to $GITHUB_OUTPUT without stripping newlines first. The inputs are DOCKER_IMAGE_NAME (inputs.docker-image-name), REPO_NAME (inputs.repo-name / github.event.repository.name), DOCKER_REGISTRY (inputs.docker-registry) and CUSTOM_TAG_PREFIX (inputs.custom-tag-prefix, or the part of the image name after ':'). The writes are: echo "docker-image=${DOCKER_IMAGE_NAME}" (lines 92, 103), echo "docker-tag=${DOCKER_TAG}" (DOCKER_TAG comes from the image name at line 102, and from the custom tag prefix at line 115), echo "docker-image=${DOCKER_REGISTRY}/${REPO_NAME}/${DOCKER_IMAGE_NAME}:${DOCKER_TAG}" (line 116) and echo "custom-tag-prefix=${CUSTOM_TAG_PREFIX}" (line 117). A value containing a newline can add extra output entries. Fix: run each value through printf '%s' "$VAR" | tr -d '\n\r' before writing it.

Locations:

- `action.yml:92`
- `action.yml:102`
- `action.yml:103`
- `action.yml:115`
- `action.yml:116`
- `action.yml:117`

### script-injection (severity: high)

Rule (b), unquoted expansion. In the 'Check if image should be built' step (line 141) and the 'Login to ECR' step (line 212), the retry helper runs its arguments as `$*  || (sleep 1 && $*) || (sleep 2 && $*)`. It is called as retry login "${DOCKER_REGISTRY}", and DOCKER_REGISTRY comes from inputs.docker-registry. The unquoted $* splits that value on whitespace and expands globs. Fix: use "$@".

Locations:

- `action.yml:141`
- `action.yml:212`

### script-injection (severity: high)

Rule (b), unquoted expansion. This is in the shell script that the 'Build docker image' step passes to nick-fields/retry as its command input, which runs it in bash. Line 246 has `IMAGE_NAME=$(echo ${DOCKER_IMAGE#"${DOCKER_REGISTRY}/${REPO_NAME}/"} | awk ...)`, where DOCKER_IMAGE comes from step outputs built from inputs and is left unquoted. Line 248 runs `${DOCKER_BUILD_SCRIPT} ...` unquoted, and DOCKER_BUILD_SCRIPT comes from inputs.docker-build-script. Fix: double-quote both expansions.

Locations:

- `action.yml:246`
- `action.yml:248`

### unpinned-uses (severity: high)

action.yml uses an action by version tag instead of a full commit SHA: `uses: nick-fields/retry@v3.0.0`. Pin it to a 40-character commit SHA.

Locations:

- `action.yml:234`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, script-injection, unpinned-uses

**Notes:**

I fixed all four findings in action.yml. Nothing was run or tested after the edits.

- **github-env-injection:** Added a `sanitize()` helper (`printf '%s' "$1" | tr -d '\n\r'`) to the 'Calculate docker image' step. Every write of `docker-image`, `docker-tag` and `custom-tag-prefix` to `$GITHUB_OUTPUT` now goes through it. The helper is only given plain variables, never a command's output, so a failing command still stops the script.
- **script-injection (retry helper):** In 'Check if image should be built' and 'Login to ECR', the retry helper now runs `"$@"` instead of the unquoted `$*`, so the registry value stays one argument and is not split or glob-expanded.
- **script-injection (build step):** In the 'Build docker image' retry command, `${DOCKER_IMAGE#...}` and `${DOCKER_BUILD_SCRIPT}` are now double-quoted. The first step already checks the build script as a single file path (`-f "${DOCKER_BUILD_DIR}/${DOCKER_BUILD_SCRIPT}"`), so quoting it matches how it is meant to be used.
- **unpinned-uses:** Pinned `nick-fields/retry` to `7152eba30c6575329ac0576536151aca5a72780e # v3.0.0`, the commit `lookup_action_sha` returned for that tag.

