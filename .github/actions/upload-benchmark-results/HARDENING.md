<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261118-220128

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261118-220128** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml points to outside actions by a branch name (@main) instead of a full 40-character commit SHA, so whatever is pushed to that branch runs next time: `uses: pytorch/test-infra/.github/actions/setup-uv@main` (line 31) and `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main` (line 115).

Locations:

- `action.yml:31`
- `action.yml:115`

### github-env-injection (severity: high)

The 'Install dependencies' step writes `echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV`. RUNNER_TEMP is read from the environment this composite action inherits; the script does not set it. The value goes into $GITHUB_ENV without the required `printf '%s' ... | tr -d '\n\r'` step, so a newline in it could add extra variables to $GITHUB_ENV. Clean the value before writing it, and quote "$GITHUB_ENV".

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned both pytorch/test-infra sub-actions (setup-uv, get-workflow-job-id) to bd1d492a2fc0fbc2310fe4ebc4c4250abdbbf25c, the upstream commit this version was built from, with a '# main' comment. The VIRTUAL_ENV value is now stripped of newlines and carriage returns with printf | tr -d '\n\r' before it goes into "$GITHUB_ENV", and "$GITHUB_ENV" is quoted. In the same file, I also quoted $GITHUB_ENV in the DEVICE_NAME and DEVICE_TYPE writes, and strip newlines from DEVICE_TYPE because it comes from command output. Nothing was run to test these changes.

