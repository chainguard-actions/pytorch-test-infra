<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--calculate-docker-image/v20261201-180602

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--calculate-docker-image/v20261201-180602** was hardened automatically. 3 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

In the 'Calculate docker image' step, values that come from inputs are written to $GITHUB_OUTPUT without the `printf '%s' ... | tr -d '\n\r'` sanitization step. These values are DOCKER_IMAGE_NAME (from inputs.docker-image-name), DOCKER_TAG (taken from the image name or from CUSTOM_TAG_PREFIX), DOCKER_REGISTRY, REPO_NAME (from inputs.repo-name or github.event.repository.name) and CUSTOM_TAG_PREFIX (from inputs.custom-tag-prefix). The offending lines include: `echo "docker-image=${DOCKER_IMAGE_NAME}" >> "${GITHUB_OUTPUT}"`, `echo "docker-tag=${DOCKER_TAG}" >> "${GITHUB_OUTPUT}"`, `echo "docker-image=${DOCKER_REGISTRY}/${REPO_NAME}/${DOCKER_IMAGE_NAME}:${DOCKER_TAG}" >> "${GITHUB_OUTPUT}"` and `echo "custom-tag-prefix=${CUSTOM_TAG_PREFIX}" >> "${GITHUB_OUTPUT}"`. A value containing a newline can inject extra step outputs.

Locations:

- `action.yml:92`
- `action.yml:102`
- `action.yml:103`
- `action.yml:115`
- `action.yml:116`
- `action.yml:117`

### script-injection (severity: high)

Rule (b): in the 'Build docker image' step, the shell script given to nick-fields/retry as `command:` expands workflow-controlled env vars without quotes. Line 246 is `IMAGE_NAME=$(echo ${DOCKER_IMAGE#"${DOCKER_REGISTRY}/${REPO_NAME}/"} | awk ...)`. DOCKER_IMAGE comes from step outputs built from inputs, and it is expanded unquoted. Line 248 is `${DOCKER_BUILD_SCRIPT} "${IMAGE_NAME}..." -t "${DOCKER_IMAGE}"`. DOCKER_BUILD_SCRIPT comes from inputs.docker-build-script, and it is expanded unquoted.

Locations:

- `action.yml:246`
- `action.yml:248`

### unpinned-uses (severity: high)

A composite action step refers to an action by a version tag instead of a full commit SHA: `uses: nick-fields/retry@v3.0.0`.

Locations:

- `action.yml:234`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, script-injection, unpinned-uses

**Notes:**

I fixed all three findings in action.yml. I haven't run anything to test it.

1. **github-env-injection:** I added a `sanitize()` helper (`printf '%s' "$1" | tr -d '\n\r'`) to the 'Calculate docker image' step. Every input-derived value written to `$GITHUB_OUTPUT` (docker-image, docker-tag, custom-tag-prefix) now goes through it, so a newline in an input can no longer add extra outputs.

2. **script-injection:** In the retry command, I quoted the `${DOCKER_IMAGE#...}` expansion and invoked the build script as `"${DOCKER_BUILD_SCRIPT}"`. The script must be a single path: the first step already checks it with `-f "${DOCKER_BUILD_DIR}/${DOCKER_BUILD_SCRIPT}"`. One behaviour change: anyone who put extra arguments in `docker-build-script` (e.g. `./build.sh --foo`) will now get a command-not-found error. Before, the shell split those arguments off.

3. **unpinned-uses:** I pinned `nick-fields/retry` to the commit for v3.0.0: `7152eba30c6575329ac0576536151aca5a72780e # v3.0.0`.

### Iteration 2

**Fixes applied:** script-injection

**Notes:**

Both copies of the retry helper in action.yml (the 'Check if image should be built' and 'Login to ECR' steps) used an unquoted `$*`. They now use `"$@"`, so the docker-registry input reaches the login function as one argument and is no longer split on spaces or expanded as a glob. Nothing else changed. A search after the edit still listed 6 `$*` matches at the old positions, but when I re-read the file the new `"$@"` was there. The search results were probably stale.

