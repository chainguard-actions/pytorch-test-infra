<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261119-192116

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261119-192116** was hardened automatically. 2 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Composite action steps use mutable branch refs instead of full 40-char commit SHAs: line 31 `uses: pytorch/test-infra/.github/actions/setup-uv@main` and line 115 `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`. Pin each to a commit SHA (e.g. `@<sha> # main`).

Locations:

- `action.yml:31`
- `action.yml:115`

### github-env-injection (severity: high)

Step 'Install dependencies' writes a value built from the inherited process env var RUNNER_TEMP to $GITHUB_ENV with no sanitization: `echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV`. RUNNER_TEMP is not set inside this run: script. Under this check, composite actions treat inherited env as workflow-controlled. Clean the value first, e.g. `safe=$(printf '%s' "${RUNNER_TEMP}/benchmark-upload-venv" | tr -d '\n\r'); echo "VIRTUAL_ENV=$safe" >> "$GITHUB_ENV"`.

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned setup-uv and get-workflow-job-id (pytorch/test-infra sub-actions) to upstream commit 7f4a746b35c7ac614b8dbfe3eb8a4e25fd23b3a4 (verified), with '# main' comment. Sanitized the VIRTUAL_ENV value written to $GITHUB_ENV with tr -d '\n\r' and quoted $GITHUB_ENV.

### Iteration 2

**Fixes applied:** github-env-injection

**Notes:**

In the 'Get device type' step, DEVICE_TYPE now has newlines stripped with printf '%s' | tr -d '\n\r' before it is written to the quoted "$GITHUB_ENV". I made the same change to the DEVICE_NAME write in the 'Get device name' step. The values are captured the same way as before, so command failures still stop the step under set -e, and an unset variable still fails under set -u.

