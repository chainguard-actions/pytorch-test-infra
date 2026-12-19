<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--calculate-docker-image/v20261219-021841

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--calculate-docker-image/v20261219-021841** was hardened automatically. 3 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Calculate docker image' writes values taken from inputs (inputs.docker-image-name, inputs.custom-tag-prefix, inputs.docker-registry, inputs.repo-name / github.event.repository.name) to $GITHUB_OUTPUT through env vars. Nothing strips newlines first. Examples: `echo "docker-image=${DOCKER_IMAGE_NAME}" >> "${GITHUB_OUTPUT}"`, `echo "docker-tag=${DOCKER_TAG}" >> ...` (DOCKER_TAG comes from DOCKER_IMAGE_NAME or CUSTOM_TAG_PREFIX), `echo "docker-image=${DOCKER_REGISTRY}/${REPO_NAME}/${DOCKER_IMAGE_NAME}:${DOCKER_TAG}"` and `echo "custom-tag-prefix=${CUSTOM_TAG_PREFIX}"`. If a value contains a newline, it can add extra step outputs. Fix: run each value through `printf '%s' "$VAR" | tr -d '\n\r'` before writing it.

Locations:

- `action.yml:92`
- `action.yml:102`
- `action.yml:103`
- `action.yml:115`
- `action.yml:116`
- `action.yml:117`

### unpinned-uses (severity: high)

action.yml references an action by a mutable tag instead of a full commit SHA: `uses: nick-fields/retry@v3.0.0`.

Locations:

- `action.yml:234`

### script-injection (severity: high)

Rule (b): the shell script in step 'Build docker image' (passed as the nick-fields/retry `command`) expands workflow-controlled data without quotes: `IMAGE_NAME=$(echo ${DOCKER_IMAGE#"${DOCKER_REGISTRY}/${REPO_NAME}/"} | awk ...)`. DOCKER_IMAGE comes from steps.calculate-image.outputs.docker-image, which is built from inputs. Because it is unquoted, the value is word-split and glob-expanded. Fix: quote the expansion, e.g. `echo "${DOCKER_IMAGE#...}"`.

Locations:

- `action.yml:246`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, unpinned-uses, script-injection

**Notes:**

Added a sanitize() helper (printf '%s' | tr -d '\n\r') to the 'Calculate docker image' step and routed every docker-image/docker-tag/custom-tag-prefix value through it (captured into SAFE_* variables first) before writing to $GITHUB_OUTPUT. Pinned nick-fields/retry to 7152eba30c6575329ac0576536151aca5a72780e # v3.0.0. Quoted the DOCKER_IMAGE prefix-strip expansion in the Build docker image retry command.

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

I replaced the unquoted $* with "$@" in both retry helpers in action.yml: the 'Check if image should be built' step and the 'Login to ECR' step. The docker-registry input now reaches login as one argument. It is no longer split on spaces or expanded as a glob. Nothing else changed: login gets the same argument for any normal registry address, and set +e leaves the retry behaviour as it was.

