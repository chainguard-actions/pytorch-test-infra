<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--calculate-docker-image/v20261221-213042

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--calculate-docker-image/v20261221-213042** was hardened automatically. 5 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Calculate docker image' writes values taken from inputs (inputs.docker-image-name, inputs.docker-registry, inputs.custom-tag-prefix, and inputs.repo-name, which falls back to github.event.repository.name) to $GITHUB_OUTPUT. The values pass through env vars DOCKER_IMAGE_NAME, DOCKER_REGISTRY, REPO_NAME, CUSTOM_TAG_PREFIX and the derived DOCKER_TAG, but newlines are never stripped with `printf '%s' ... | tr -d '\n\r'` before the write. Examples: `echo "docker-image=${DOCKER_IMAGE_NAME}" >> "${GITHUB_OUTPUT}"`, `echo "docker-image=${DOCKER_REGISTRY}/${REPO_NAME}/${DOCKER_IMAGE_NAME}:${DOCKER_TAG}" >> "${GITHUB_OUTPUT}"`, `echo "custom-tag-prefix=${CUSTOM_TAG_PREFIX}" >> "${GITHUB_OUTPUT}"`. A value containing a newline can add extra output keys.

Locations:

- `action.yml:92`
- `action.yml:102`
- `action.yml:103`
- `action.yml:115`
- `action.yml:116`
- `action.yml:117`

### unpinned-uses (severity: high)

action.yml pins a third-party action to a version tag instead of a full 40-character commit SHA: `uses: nick-fields/retry@v3.0.0`.

Locations:

- `action.yml:234`

### script-injection (severity: high)

Rule (b): step 'Build docker image' passes a bash script to nick-fields/retry as `command`, and that script expands workflow-controlled data without quotes. `IMAGE_NAME=$(echo ${DOCKER_IMAGE#"${DOCKER_REGISTRY}/${REPO_NAME}/"} | awk ...)` leaves DOCKER_IMAGE unquoted (it comes from a step output built from inputs). `${DOCKER_BUILD_SCRIPT} "${IMAGE_NAME}..."` runs the unquoted input inputs.docker-build-script. Quote both expansions.

Locations:

- `action.yml:246`
- `action.yml:248`

### script-injection (severity: high)

Rule (b): in step 'Check if image should be built', the retry helper runs `$*  || (sleep 1 && $*) || (sleep 2 && $*)`. It is called as `retry login "${DOCKER_REGISTRY}"`, so the input-derived DOCKER_REGISTRY value is re-expanded unquoted (word splitting and globbing). Use "$@".

Locations:

- `action.yml:141`

### script-injection (severity: high)

Rule (b): in step 'Login to ECR', the retry helper runs `$*  || (sleep 1 && $*) || (sleep 2 && $*)`. It is called as `retry login "${DOCKER_REGISTRY}"`, so the input-derived DOCKER_REGISTRY value is re-expanded unquoted. Use "$@".

Locations:

- `action.yml:212`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, unpinned-uses, script-injection

**Notes:**

All three findings are fixed, all in action.yml. Nothing was run to test the changes.

- **github-env-injection:** the 'Calculate docker image' step now strips newlines and carriage returns from docker-image, docker-tag and custom-tag-prefix before writing them to $GITHUB_OUTPUT. It uses a small sanitize helper (printf '%s' | tr -d '\n\r'). Each value is stored in a variable first and then written, so a failing command still stops the step under set -e.
- **unpinned-uses:** nick-fields/retry is now pinned to the full commit SHA 7152eba30c6575329ac0576536151aca5a72780e, with a # v3.0.0 comment to keep the tag readable.
- **script-injection:**
  - In both login steps ('Check if image should be built' and 'Login to ECR'), the retry helper now runs "$@" instead of $*, so the registry value is passed as one argument instead of being re-split.
  - In 'Build docker image', the DOCKER_IMAGE expansion inside the echo is now quoted, and so is the build-script call ("${DOCKER_BUILD_SCRIPT}").

One behaviour change: quoting the build-script input means it is now treated as a single path (the default is ./build.sh). A caller who put extra arguments in that input would now have them treated as part of the path.

