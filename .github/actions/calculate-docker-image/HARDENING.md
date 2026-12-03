<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--calculate-docker-image/v20261203-022143

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--calculate-docker-image/v20261203-022143** was hardened automatically. 3 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

The 'Calculate docker image' step writes values that come from inputs to $GITHUB_OUTPUT without first running them through printf '%s' ... | tr -d '\n\r'. The values are DOCKER_IMAGE_NAME (inputs.docker-image-name), REPO_NAME (inputs.repo-name / github.event.repository.name), DOCKER_REGISTRY (inputs.docker-registry), CUSTOM_TAG_PREFIX (inputs.custom-tag-prefix or derived from the image name) and DOCKER_TAG, which is taken from DOCKER_IMAGE_NAME. Examples: `echo "docker-image=${DOCKER_IMAGE_NAME}" >> "${GITHUB_OUTPUT}"`, `echo "docker-image=${DOCKER_REGISTRY}/${REPO_NAME}/${DOCKER_IMAGE_NAME}:${DOCKER_TAG}" >> "${GITHUB_OUTPUT}"` and `echo "custom-tag-prefix=${CUSTOM_TAG_PREFIX}" >> "${GITHUB_OUTPUT}"`. A value containing a newline can inject extra step outputs.

Locations:

- `action.yml:92`
- `action.yml:103`
- `action.yml:116`
- `action.yml:117`

### script-injection (severity: high)

Rule (b): the 'Build docker image' step's shell command (nick-fields/retry `command:`, run by bash) expands workflow-controlled env vars without double quotes. `IMAGE_NAME=$(echo ${DOCKER_IMAGE#"${DOCKER_REGISTRY}/${REPO_NAME}/"} | awk ...)` leaves DOCKER_IMAGE unquoted, and DOCKER_IMAGE is derived from inputs. `${DOCKER_BUILD_SCRIPT} "${IMAGE_NAME}..."` expands inputs.docker-build-script unquoted, so the shell word-splits and glob-expands it.

Locations:

- `action.yml:246`
- `action.yml:248`

### unpinned-uses (severity: high)

A composite step uses a version tag instead of a full commit SHA: `uses: nick-fields/retry@v3.0.0`.

Locations:

- `action.yml:234`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, script-injection, unpinned-uses

**Notes:**

I fixed all three findings in action.yml.

- **github-env-injection:** I added a `sanitize()` helper (`printf '%s' | tr -d '\n\r'`) to the 'Calculate docker image' step. The docker-image, docker-tag and custom-tag-prefix values now go through it before they are written to $GITHUB_OUTPUT. Each value is cleaned in its own assignment, so a failing command still stops the step under set -e.
- **script-injection:** In the 'Build docker image' retry command, DOCKER_IMAGE is now quoted and passed to awk with `printf '%s\n'`. DOCKER_BUILD_SCRIPT is now run as `"${DOCKER_BUILD_SCRIPT}"`. Quoting the script is safe because the action already treats it as one file path: it checks it with `-f "${DOCKER_BUILD_DIR}/${DOCKER_BUILD_SCRIPT}"`, and the default is `./build.sh`. The one behaviour change is that a value with arguments after the path, such as `./build.sh --foo`, would no longer work; that same value already fails the `-f` check upstream.
- **unpinned-uses:** `nick-fields/retry` is pinned to `7152eba30c6575329ac0576536151aca5a72780e # v3.0.0`. I got the SHA from lookup_action_sha.

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In action.yml, the retry() helper in the 'Check if image should be built' and 'Login to ECR' steps used an unquoted $*, so the shell split the docker-registry input on spaces and expanded wildcards in it. Both copies now use "$@", which passes each argument through unchanged, so retry login "${DOCKER_REGISTRY}" gets the registry value exactly as given. I read both lines back to confirm the change; nothing was run. A later codebase search still showed the old $* at those lines, but the file itself has the new text, so the search results seem to have been out of date.

