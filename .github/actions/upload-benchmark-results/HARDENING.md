<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261109-192709

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261109-192709** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Composite action steps use mutable branch refs rather than 40-character commit SHAs: `uses: pytorch/test-infra/.github/actions/setup-uv@main` (line 31) and `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main` (line 116). Pin each one to a full commit SHA.

Locations:

- `action.yml:31`
- `action.yml:116`

### github-env-injection (severity: high)

The 'Install dependencies' step writes `echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV`. RUNNER_TEMP is an inherited process env var that this run: script reads but does not set, and it goes to GITHUB_ENV without the `printf '%s' ... | tr -d '\n\r'` sanitization step. Sanitize the value before writing it, and quote "$GITHUB_ENV".

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned pytorch/test-infra setup-uv and get-workflow-job-id from @main to the upstream commit 0569df511711f70601c984fe3a93dac324afc9ce (the upstream_commit this mirror version was built from). Sanitized VIRTUAL_ENV (and DEVICE_TYPE) with printf | tr -d '\n\r' before writing to GITHUB_ENV, and quoted "$GITHUB_ENV" in all writes.

