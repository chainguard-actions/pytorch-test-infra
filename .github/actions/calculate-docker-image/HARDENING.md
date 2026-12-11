<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--calculate-docker-image/v20261210-213405

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--calculate-docker-image/v20261210-213405** was hardened automatically. 3 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Calculate docker image' writes values taken from workflow inputs to $GITHUB_OUTPUT without first stripping newlines with printf '%s' ... | tr -d '\n\r'. The inputs are DOCKER_IMAGE_NAME (inputs.docker-image-name), DOCKER_TAG and CUSTOM_TAG_PREFIX (taken from inputs.docker-image-name or inputs.custom-tag-prefix), DOCKER_REGISTRY (inputs.docker-registry) and REPO_NAME (inputs.repo-name). Offending lines: `echo "docker-image=${DOCKER_IMAGE_NAME}" >> "${GITHUB_OUTPUT}"`, `echo "docker-tag=${DOCKER_TAG}" >> "${GITHUB_OUTPUT}"`, `echo "docker-image=${DOCKER_REGISTRY}/${REPO_NAME}/${DOCKER_IMAGE_NAME}:${DOCKER_TAG}" >> "${GITHUB_OUTPUT}"` and `echo "custom-tag-prefix=${CUSTOM_TAG_PREFIX}" >> "${GITHUB_OUTPUT}"`. A value containing a newline can inject extra step outputs.

Locations:

- `action.yml:92`
- `action.yml:102`
- `action.yml:103`
- `action.yml:115`
- `action.yml:116`
- `action.yml:117`

### script-injection (severity: high)

Rule (b): unquoted shell expansion of workflow-controlled data in the shell script of step 'Build docker image'. The script is passed to nick-fields/retry as `command:` and run by bash. Offending lines: `IMAGE_NAME=$(echo ${DOCKER_IMAGE#"${DOCKER_REGISTRY}/${REPO_NAME}/"} | awk ...)`, where DOCKER_IMAGE (a step output built from inputs) is expanded unquoted, and `${DOCKER_BUILD_SCRIPT} "${IMAGE_NAME}..." -t "${DOCKER_IMAGE}"`, where inputs.docker-build-script is expanded unquoted and therefore split on whitespace and glob-expanded. Both expansions should be double-quoted.

Locations:

- `action.yml:246`
- `action.yml:248`

### unpinned-uses (severity: high)

A composite step uses an action by a mutable tag instead of a full 40-character commit SHA: `uses: nick-fields/retry@v3.0.0`.

Locations:

- `action.yml:234`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, script-injection, unpinned-uses

**Notes:**

All three findings are fixed in action.yml. I haven't run the action after the changes.

- **github-env-injection:** the 'Calculate docker image' step now has a small `sanitize()` helper (`printf '%s' | tr -d '\n\r'`). The step stores the cleaned value in its own variable first, then writes that variable to $GITHUB_OUTPUT. This covers every docker-image, docker-tag and custom-tag-prefix output, so a newline in an input can no longer add extra outputs.
- **script-injection:** in the 'Build docker image' command, `DOCKER_IMAGE` (inside `echo` in the IMAGE_NAME line) and `DOCKER_BUILD_SCRIPT` are now double-quoted. I quoted the build script as a single word because it is one path, not a list of arguments: the first step checks it with `-f "${DOCKER_BUILD_DIR}/${DOCKER_BUILD_SCRIPT}"`, and the default is `./build.sh`. One side effect: a caller who passed extra words in `docker-build-script` (for example a script name followed by arguments) would now have the whole string treated as one file name and fail. That form already failed the existing `-f` check, so the action would have skipped the build anyway.
- **unpinned-uses:** `nick-fields/retry@v3.0.0` is now pinned to its commit, `7152eba30c6575329ac0576536151aca5a72780e # v3.0.0`, which I looked up rather than guessed.

### Iteration 2

**Fixes applied:** script-injection

**Notes:**

In action.yml, the retry helper in two steps ('Check if image should be built' and 'Login to ECR') now uses "$@" in place of an unquoted $*. Before, it expanded its arguments as $* || (sleep 1 && $*) || (sleep 2 && $*). Each argument now goes through as one word, so the registry value from the inputs is no longer split on spaces or expanded as a glob. The retry behaviour is the same as before. No tests or runs were done for this change.

