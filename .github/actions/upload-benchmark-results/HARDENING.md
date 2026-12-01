<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261119-192116

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261119-192116** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Two composite action steps point to a branch name instead of a full 40-character commit SHA: 'uses: pytorch/test-infra/.github/actions/setup-uv@main' (line 31) and 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main' (line 123). Whoever controls that branch can change the code these steps run. Pin each one to a commit SHA.

Locations:

- `action.yml:31`
- `action.yml:123`

### github-env-injection (severity: high)

The 'Install dependencies' step runs 'echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV'. RUNNER_TEMP comes from the process environment rather than being set in this script, and the value is not passed through printf '%s' ... | tr -d '\n\r' before the write, so the check treats it as unsanitized. The runner normally sets RUNNER_TEMP and a workflow cannot easily override it, so the real risk is low. The fix is still simple: safe=$(printf '%s' "${RUNNER_TEMP}/benchmark-upload-venv" | tr -d '\n\r'); echo "VIRTUAL_ENV=$safe" >> "$GITHUB_ENV".

Locations:

- `action.yml:42`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

I pinned the setup-uv and get-workflow-job-id sub-actions to the upstream commit 7f4a746b35c7ac614b8dbfe3eb8a4e25fd23b3a4 (# v20261119-192116). It is the commit this mirror version was built from, and lookup_action_sha confirmed it exists in pytorch/test-infra. The VIRTUAL_ENV value written to $GITHUB_ENV now goes through printf '%s' | tr -d '\n\r' first, and "$GITHUB_ENV" is quoted. I did not run the action after these edits.

