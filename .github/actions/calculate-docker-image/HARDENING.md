<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--calculate-docker-image/v20261130-201607

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--calculate-docker-image/v20261130-201607** was hardened automatically. 3 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Calculate docker image' writes values taken from inputs and the github context straight to $GITHUB_OUTPUT. The tr -d '\n\r' sanitization is never applied. Affected values: DOCKER_IMAGE_NAME (inputs.docker-image-name), REPO_NAME (inputs.repo-name / github.event.repository.name), DOCKER_REGISTRY (inputs.docker-registry), CUSTOM_TAG_PREFIX (inputs.custom-tag-prefix) and DOCKER_TAG, which is built from those inputs. Example lines: echo "docker-image=${DOCKER_IMAGE_NAME}" >> "${GITHUB_OUTPUT}"; echo "docker-tag=${DOCKER_TAG}" >> "${GITHUB_OUTPUT}"; echo "docker-image=${DOCKER_REGISTRY}/${REPO_NAME}/${DOCKER_IMAGE_NAME}:${DOCKER_TAG}" >> "${GITHUB_OUTPUT}"; echo "custom-tag-prefix=${CUSTOM_TAG_PREFIX}" >> "${GITHUB_OUTPUT}". A value containing a newline can inject extra step outputs.

Locations:

- `action.yml:92`
- `action.yml:102`
- `action.yml:103`
- `action.yml:115`
- `action.yml:116`
- `action.yml:117`

### script-injection (severity: high)

Rule (b), unquoted expansion of workflow-controlled data. Step 'Build docker image' passes a shell script to nick-fields/retry as its command. The script expands DOCKER_IMAGE without quotes: IMAGE_NAME=$(echo ${DOCKER_IMAGE#"${DOCKER_REGISTRY}/${REPO_NAME}/"} | awk -F '[:,]' '{print $1}'). DOCKER_IMAGE is a step output built from inputs. The script also runs ${DOCKER_BUILD_SCRIPT} unquoted (from inputs.docker-build-script): ${DOCKER_BUILD_SCRIPT} "${IMAGE_NAME}..." -t "${DOCKER_IMAGE}". Both should be double-quoted.

Locations:

- `action.yml:246`
- `action.yml:248`

### unpinned-uses (severity: high)

A composite action step references an action by a tag instead of a full commit SHA: 'uses: nick-fields/retry@v3.0.0'.

Locations:

- `action.yml:234`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, script-injection, unpinned-uses

**Notes:**

All three findings are fixed in action.yml. Nothing was run to test the changes.

1. github-env-injection: the 'Calculate docker image' step now has a small sanitize() helper that removes newlines and carriage returns (printf '%s' | tr -d '\n\r'). Every value written to $GITHUB_OUTPUT goes through it first: docker-image, docker-tag and custom-tag-prefix. Each result is stored in a variable before it is written, so the step still stops if a command fails, as it did before.
2. script-injection: in the 'Build docker image' command, ${DOCKER_IMAGE#...} is now double-quoted inside the echo, and the build script is called as "${DOCKER_BUILD_SCRIPT}". The input is documented as a single script path, so quoting it does not change how it is called.
3. unpinned-uses: nick-fields/retry@v3.0.0 is now pinned to commit 7152eba30c6575329ac0576536151aca5a72780e, with a '# v3.0.0' comment so the version stays readable.

### Iteration 2

**Fixes applied:** script-injection

**Notes:**

Changed the retry helper in the 'Check if image should be built' and 'Login to ECR' steps from `$* || (sleep 1 && $*) || (sleep 2 && $*)` to `"$@" || (sleep 1 && "$@") || (sleep 2 && "$@")`. Arguments now pass through unchanged: no word splitting, no glob expansion. The helper still retries the same way and login() still gets the registry as $1.

