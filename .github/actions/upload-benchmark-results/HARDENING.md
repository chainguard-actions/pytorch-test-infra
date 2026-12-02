<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261112-155209

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261112-155209** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Composite action steps use mutable branch refs instead of full 40-char commit SHAs: `uses: pytorch/test-infra/.github/actions/setup-uv@main` (line 31) and `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main` (line 116).

Locations:

- `action.yml:31`
- `action.yml:116`

### github-env-injection (severity: high)

The 'Install dependencies' step writes `echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV`. RUNNER_TEMP is an inherited process env var that this script reads but does not set, and it goes into $GITHUB_ENV without the `printf '%s' ... | tr -d '\n\r'` sanitization step first. The runner normally sets this variable, so the real risk is low. The check's rule still flags it, so it should be sanitized (and $GITHUB_ENV should be quoted).

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned the two pytorch/test-infra sub-actions, setup-uv and get-workflow-job-id, to the upstream commit 6f7274a0eff04dd4f8ada574e4e144610cece2c8 (v20261112-155209) in place of @main. lookup_action_sha returned that same SHA. In the Install dependencies step, the VIRTUAL_ENV value now goes through printf | tr -d '\n\r' before it is written, and $GITHUB_ENV is quoted. I also quoted $GITHUB_ENV in the DEVICE_NAME write and stripped newlines from DEVICE_TYPE before writing it, since that value comes from command output. DEVICE_TYPE keeps its set -u behavior: if it was never set, the step still fails as it did before.

