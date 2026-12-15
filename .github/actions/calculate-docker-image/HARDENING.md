<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--calculate-docker-image/v20261214-225716

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--calculate-docker-image/v20261214-225716** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Calculate docker image' writes values taken from inputs and the github context to $GITHUB_OUTPUT without first stripping newlines with printf '%s' ... | tr -d '\n\r'. DOCKER_IMAGE_NAME comes from inputs.docker-image-name, DOCKER_REGISTRY from inputs.docker-registry, REPO_NAME from inputs.repo-name or github.event.repository.name, and CUSTOM_TAG_PREFIX from inputs.custom-tag-prefix (or is derived from DOCKER_IMAGE_NAME). DOCKER_TAG is also derived from the input. Affected writes: echo "docker-image=${DOCKER_IMAGE_NAME}" (lines 92 and 103), echo "docker-tag=${DOCKER_TAG}" (line 102), echo "docker-image=${DOCKER_REGISTRY}/${REPO_NAME}/${DOCKER_IMAGE_NAME}:${DOCKER_TAG}" (line 116) and echo "custom-tag-prefix=${CUSTOM_TAG_PREFIX}" (line 117). A newline in any of these values lets the caller inject extra step outputs.

Locations:

- `action.yml:92`
- `action.yml:103`
- `action.yml:116`
- `action.yml:117`

### unpinned-uses (severity: high)

A composite action step references an action by a mutable tag instead of a full 40-character commit SHA: 'uses: nick-fields/retry@v3.0.0'.

Locations:

- `action.yml:234`

### script-injection (severity: high)

Rule (b): workflow-controlled data is expanded without quotes. In the 'Check if image should be built' step (line 141) and the 'Login to ECR' step (line 212), the retry() helper runs '$*  || (sleep 1 && $*) || (sleep 2 && $*)'. This re-expands its arguments without quotes, including the value of DOCKER_REGISTRY (from inputs.docker-registry), so the value is word-split and glob-expanded before it runs as a command. The quoted form "$@" avoids this. The 'Build docker image' step's shell command (passed to nick-fields/retry's command: input) has the same problem at line 246: 'IMAGE_NAME=$(echo ${DOCKER_IMAGE#"${DOCKER_REGISTRY}/${REPO_NAME}/"} | awk ...)' expands DOCKER_IMAGE (a step output derived from inputs) without quotes. At line 248, ${DOCKER_BUILD_SCRIPT} (from inputs.docker-build-script) also runs without quotes.

Locations:

- `action.yml:141`
- `action.yml:212`
- `action.yml:246`
- `action.yml:248`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, unpinned-uses, script-injection

**Notes:**

I fixed all three findings in action.yml. Nothing has been run or tested.

1. github-env-injection: In the 'Calculate docker image' step, every value written to $GITHUB_OUTPUT (docker-image, docker-tag, custom-tag-prefix) now has newlines stripped first with printf '%s' | tr -d '\n\r', then goes through a SAFE_* variable.

2. unpinned-uses: nick-fields/retry is now pinned to the full commit 7152eba30c6575329ac0576536151aca5a72780e (v3.0.0), which I looked up rather than guessed.

3. script-injection:
- The retry() helper in the 'Check if image should be built' and 'Login to ECR' steps now uses quoted "$@" instead of $*, so its arguments aren't word-split or glob-expanded.
- In 'Build docker image', the ${DOCKER_IMAGE#...} expansion fed to awk is now quoted.
- The build script is now invoked as "${DOCKER_BUILD_SCRIPT}". This is a behaviour change: a docker-build-script value that contains spaces now runs as one file path instead of being split into a command plus arguments, so a value like 'bash build.sh' would stop working. I quoted it anyway because the action's first step already checks that docker-build-dir/docker-build-script exists as a single file.

