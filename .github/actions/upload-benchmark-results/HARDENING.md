<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261119-192116

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261119-192116** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml points two composite steps at the mutable branch ref @main instead of a full 40-character commit SHA: line 31 'uses: pytorch/test-infra/.github/actions/setup-uv@main' and line 115 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main'.

Locations:

- `action.yml:31`
- `action.yml:115`

### github-env-injection (severity: high)

The 'Install dependencies' step writes to $GITHUB_ENV using RUNNER_TEMP, an env var the composite action inherits and does not set in its own script: 'echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV'. The value is not first cleaned with printf '%s' ... | tr -d '\n\r', so a newline in the inherited value could inject extra environment variables.

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned setup-uv and get-workflow-job-id sub-actions to upstream commit 7f4a746b35c7ac614b8dbfe3eb8a4e25fd23b3a4 (the commit this version was built from, keeping the action and its sibling actions consistent) instead of @main. The VIRTUAL_ENV value written to GITHUB_ENV now goes through printf '%s' | tr -d '\n\r' first, and $GITHUB_ENV is quoted.

