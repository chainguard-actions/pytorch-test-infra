<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261125-022556

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261125-022556** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml references composite steps by mutable branch instead of a 40-char commit SHA: 'uses: pytorch/test-infra/.github/actions/setup-uv@main' and 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main'.

Locations:

- `action.yml:31`
- `action.yml:117`

### github-env-injection (severity: high)

Step 'Install dependencies' writes a value derived from the inherited process env var RUNNER_TEMP to $GITHUB_ENV without sanitization: 'echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV'. Composite actions inherit env from the caller, so apply printf '%s' ... | tr -d '\n\r' before writing.

Locations:

- `action.yml:41`

### github-env-injection (severity: high)

Step 'Get device type' writes DEVICE_TYPE to $GITHUB_ENV without sanitization: 'echo "DEVICE_TYPE=$DEVICE_TYPE" >> $GITHUB_ENV'. The script picks a branch based on the inherited env var DEVICE_NAME. If no branch matches, it writes an inherited DEVICE_TYPE value as-is, and the tool output it captures may contain newlines. Sanitize it with printf '%s' "$DEVICE_TYPE" | tr -d '\n\r' first.

Locations:

- `action.yml:99`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned the setup-uv and get-workflow-job-id sub-actions to pytorch/test-infra commit 13fc79c71b9a7c86a46d898782991a6418778f0b. I picked this commit because it is upstream_commit, the commit this mirror version was built from, and confirmed it with lookup_action_sha. Each pin keeps a '# main' comment. The values written to GITHUB_ENV for VIRTUAL_ENV, DEVICE_TYPE and DEVICE_NAME now go through printf '%s' ... | tr -d '\n\r' first, and $GITHUB_ENV is quoted. DEVICE_NAME was not listed in the findings; I sanitized it too to be safe. The behaviour under set -u is unchanged: if DEVICE_TYPE is unset, the step still fails as it did upstream. Nothing was run or tested.

