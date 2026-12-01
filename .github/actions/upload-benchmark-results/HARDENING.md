<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261103-202628

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261103-202628** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml composite steps reference actions by a mutable branch ref instead of a full 40-char commit SHA: line 31 `uses: pytorch/test-infra/.github/actions/setup-uv@main` and line 115 `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`.

Locations:

- `action.yml:31`
- `action.yml:115`

### github-env-injection (severity: high)

Step 'Install dependencies' writes a value built from the inherited process env var RUNNER_TEMP to $GITHUB_ENV with no sanitization: `echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV`. The step doesn't set RUNNER_TEMP itself, so under this check it counts as untrusted, and no `printf '%s' ... | tr -d '\n\r'` runs before the write. The target path is also not quoted. Fix: safe=$(printf '%s' "${RUNNER_TEMP}/benchmark-upload-venv" | tr -d '\n\r'); echo "VIRTUAL_ENV=$safe" >> "$GITHUB_ENV".

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned pytorch/test-infra setup-uv and get-workflow-job-id to upstream_commit e9b5b0a4c36ebfde49dec880ae77705038009471 (confirmed it resolves; '# main' comment kept). Sanitized the VIRTUAL_ENV value written to $GITHUB_ENV with printf|tr -d '\n\r' and quoted "$GITHUB_ENV". Also stripped newlines from DEVICE_TYPE (built from command output) and quoted $GITHUB_ENV on the DEVICE_NAME write as defensive hardening.

