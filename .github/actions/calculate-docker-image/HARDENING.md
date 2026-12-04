<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--calculate-docker-image/v20261203-172100

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--calculate-docker-image/v20261203-172100** was hardened automatically. 3 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

The 'Calculate docker image' step writes values built from untrusted input to $GITHUB_OUTPUT without first stripping newlines with `printf '%s' ... | tr -d '\n\r'`. The values come from inputs.docker-image-name, inputs.docker-registry, inputs.repo-name / github.event.repository.name and inputs.custom-tag-prefix, plus DOCKER_TAG and CUSTOM_TAG_PREFIX, which are derived from them. The writes are: `echo "docker-image=${DOCKER_IMAGE_NAME}" >> "${GITHUB_OUTPUT}"`, `echo "docker-tag=${DOCKER_TAG}" >> "${GITHUB_OUTPUT}"`, `echo "docker-image=${DOCKER_REGISTRY}/${REPO_NAME}/${DOCKER_IMAGE_NAME}:${DOCKER_TAG}" >> "${GITHUB_OUTPUT}"` and `echo "custom-tag-prefix=${CUSTOM_TAG_PREFIX}" >> "${GITHUB_OUTPUT}"`. A value containing a newline can add extra outputs, such as forged docker-image or skip values, which later steps then use.

Locations:

- `action.yml:92`
- `action.yml:102`
- `action.yml:103`
- `action.yml:115`
- `action.yml:116`
- `action.yml:117`

### unpinned-uses (severity: high)

A composite step uses an action by a mutable tag instead of a full 40-character commit SHA: `uses: nick-fields/retry@v3.0.0`.

Locations:

- `action.yml:234`

### script-injection (severity: high)

Rule (b): the 'Build docker image' step's shell command (run by bash through nick-fields/retry) expands workflow-controlled env vars without quotes. `IMAGE_NAME=$(echo ${DOCKER_IMAGE#"${DOCKER_REGISTRY}/${REPO_NAME}/"} | awk -F '[:,]' '{print $1}')` leaves DOCKER_IMAGE (a step output built from inputs) unquoted. `${DOCKER_BUILD_SCRIPT} "${IMAGE_NAME}..." -t "${DOCKER_IMAGE}"` runs the unquoted inputs.docker-build-script value as a command, so the shell splits it on whitespace and expands globs.

Locations:

- `action.yml:246`
- `action.yml:248`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, unpinned-uses, script-injection

**Notes:**

All three findings are fixed in action.yml. I only edited the file and did not run the action.

- **github-env-injection:** added a `sanitize()` helper (`printf '%s' | tr -d '\n\r'`) to the 'Calculate docker image' step. Every docker-image, docker-tag and custom-tag-prefix value now goes into its own variable with a plain assignment and is sanitized before it is written to $GITHUB_OUTPUT. The commands that produce these values are not wrapped inside the sanitize call, so a failing command still stops the step under `set -e`.
- **unpinned-uses:** pinned `nick-fields/retry` to `7152eba30c6575329ac0576536151aca5a72780e # v3.0.0`. I looked up the SHA rather than guessing it.
- **script-injection:** the IMAGE_NAME line now passes DOCKER_IMAGE quoted, through `printf '%s\n'` instead of an unquoted `echo`. The build script is now run as `BUILD_CMD=(${DOCKER_BUILD_SCRIPT})` followed by `"${BUILD_CMD[@]}" ...`. This splits it on whitespace and expands globs exactly as upstream's unquoted call did, so a build script given with arguments still works. Nothing in the value is executed as shell code (`$(...)`, `;` and pipes stay literal text).

### Iteration 2

**Fixes applied:** script-injection

**Notes:**

Both script-injection findings are fixed. The `retry` helper in action.yml is defined twice, once in the 'Check if image should be built' step and once in the 'Login to ECR' step. Both copies passed their arguments on unquoted with `$*`, so the registry name from the `docker-registry` input was split on whitespace and expanded as a glob pattern. Both copies now use `"$@"`, which keeps each argument as one word. The command still runs and retries exactly as before. Nothing was run to test the change.

