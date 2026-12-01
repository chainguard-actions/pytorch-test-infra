<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261125-223308

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261125-223308** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has composite steps that reference actions by a mutable branch instead of a full 40-character commit SHA: 'uses: pytorch/test-infra/.github/actions/setup-uv@main' and 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main'.

Locations:

- `action.yml:31`
- `action.yml:115`

### github-env-injection (severity: high)

The 'Install dependencies' step writes 'echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV'. The script does not set RUNNER_TEMP itself; it comes from the process environment, which a composite action inherits from the calling workflow. The value is written to $GITHUB_ENV without first being passed through printf '%s' ... | tr -d '\n\r', so a newline in it could add extra environment variables. Fix: safe=$(printf '%s' "${RUNNER_TEMP}/benchmark-upload-venv" | tr -d '\n\r'); echo "VIRTUAL_ENV=$safe" >> "$GITHUB_ENV".

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned both pytorch/test-infra sub-actions (setup-uv, get-workflow-job-id) to d50cbade0e174f113111122f50b7a814b9b4c61d. That is the upstream_commit this mirror version was built from, so they stay in step with the rest of the action. Kept '# main' as a comment. In the Install dependencies step, the VIRTUAL_ENV value now has newlines removed with printf | tr -d '\n\r' before it goes to "$GITHUB_ENV", and $GITHUB_ENV is now quoted. Nothing has been run or tested yet. Not flagged and left unchanged: the DEVICE_NAME and DEVICE_TYPE lines that write to $GITHUB_ENV still don't remove newlines.

