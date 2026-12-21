<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--calculate-docker-image/v20261218-182821

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--calculate-docker-image/v20261218-182821** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Calculate docker image' (id: calculate-image) writes values taken from inputs straight to $GITHUB_OUTPUT without first running printf '%s' ... | tr -d '\n\r' on them. The inputs are docker-image-name, docker-registry, custom-tag-prefix and repo-name (repo-name falls back to github.event.repository.name). The affected writes are: echo "docker-image=${DOCKER_IMAGE_NAME}" (lines 92, 103), echo "docker-tag=${DOCKER_TAG}" (lines 102, 115; DOCKER_TAG comes from DOCKER_IMAGE_NAME or CUSTOM_TAG_PREFIX), echo "docker-image=${DOCKER_REGISTRY}/${REPO_NAME}/${DOCKER_IMAGE_NAME}:${DOCKER_TAG}" (line 116) and echo "custom-tag-prefix=${CUSTOM_TAG_PREFIX}" (line 117). If a value contains a newline, it can add extra output entries.

Locations:

- `action.yml:92`
- `action.yml:102`
- `action.yml:103`
- `action.yml:115`
- `action.yml:116`
- `action.yml:117`

### unpinned-uses (severity: high)

action.yml points to a third-party action by a mutable tag instead of a full 40-character commit SHA: 'uses: nick-fields/retry@v3.0.0' (line 234).

Locations:

- `action.yml:234`

### script-injection (severity: high)

Rule (b), unquoted shell expansion of workflow-controlled data. Step 'Build docker image' passes a bash script to nick-fields/retry as its 'command' input, which runs it the same way as a run: block. Line 246, 'IMAGE_NAME=$(echo ${DOCKER_IMAGE#"${DOCKER_REGISTRY}/${REPO_NAME}/"} | awk ...)', expands DOCKER_IMAGE unquoted. DOCKER_IMAGE comes from steps.calculate-image.outputs.docker-image, which is built from inputs. The next command line, '${DOCKER_BUILD_SCRIPT} "${IMAGE_NAME}..." -t "${DOCKER_IMAGE}"', also runs the unquoted inputs.docker-build-script value. Both expansions should be double-quoted.

Locations:

- `action.yml:246`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, unpinned-uses, script-injection

**Notes:**

I fixed all three findings in hardened/action/action.yml. Nothing has been run or tested.

- **github-env-injection:** in the 'Calculate docker image' step, every value written to $GITHUB_OUTPUT (docker-image, docker-tag, custom-tag-prefix) now passes through printf '%s' ... | tr -d '\n\r' and is saved to a SAFE_* variable before the write. The logic around those writes is unchanged.
- **unpinned-uses:** nick-fields/retry is now pinned to commit 7152eba30c6575329ac0576536151aca5a72780e, with a # v3.0.0 comment.
- **script-injection:** in the 'Build docker image' command, the DOCKER_IMAGE prefix-strip passed to echo and the DOCKER_BUILD_SCRIPT invocation are now double-quoted.

One behaviour change from quoting DOCKER_BUILD_SCRIPT: anyone who put extra flags in docker-build-script (e.g. './build.sh --foo') will now get a 'file not found' error. Before, the shell split those words apart and the flags reached the script. I think this is unlikely to matter: the calculate step already requires that input to name one existing file, so a value with flags would have skipped the build anyway.

