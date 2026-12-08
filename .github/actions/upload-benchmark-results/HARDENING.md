<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261208-132919

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261208-132919** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has composite steps that reference actions by branch name instead of a full 40-character commit SHA: line 31 `uses: pytorch/test-infra/.github/actions/setup-uv@main` and line 113 `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`.

Locations:

- `action.yml:31`
- `action.yml:113`

### github-env-injection (severity: high)

The 'Install dependencies' step runs `echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV`. RUNNER_TEMP is a process env var this composite action inherits, and the script does not set it itself. It goes into $GITHUB_ENV without first passing through `printf '%s' ... | tr -d '\n\r'`, so a newline in the value could inject extra environment variables. $GITHUB_ENV is also unquoted on this line.

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned pytorch/test-infra setup-uv and get-workflow-job-id to 485af213861f9c37024e9ce8e83b684943bbd0f1 (the upstream commit, checked with lookup_action_sha) and kept a '# main' comment. VIRTUAL_ENV now passes through printf | tr -d '\n\r' before it is written to $GITHUB_ENV, and $GITHUB_ENV is quoted. Two changes go beyond the findings: I quoted $GITHUB_ENV on the DEVICE_NAME write, and DEVICE_TYPE now has newlines stripped before it is written. Nothing was run to test these edits. The action still calls scripts at ${GITHUB_ACTION_PATH}/../../scripts, a path outside this action's folder. I left that as upstream wrote it.

