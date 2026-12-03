<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261125-223308

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261125-223308** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Composite steps in action.yml use mutable branch refs where a commit SHA is required: line 31 `uses: pytorch/test-infra/.github/actions/setup-uv@main` and line 124 `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`. Pin both to a full 40-character commit SHA.

Locations:

- `action.yml:31`
- `action.yml:124`

### github-env-injection (severity: high)

The 'Install dependencies' step writes `echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV`. RUNNER_TEMP is a process env var that this run: script reads but does not set, and a composite action inherits its env from the calling workflow. The value goes into $GITHUB_ENV without the required `printf '%s' ... | tr -d '\n\r'` step. Fix: compute `safe=$(printf '%s' "${RUNNER_TEMP}/benchmark-upload-venv" | tr -d '\n\r')`, then write `echo "VIRTUAL_ENV=$safe" >> "$GITHUB_ENV"`.

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned pytorch/test-infra setup-uv and get-workflow-job-id to the upstream commit d50cbade0e174f113111122f50b7a814b9b4c61d (confirmed via lookup), the same test-infra commit this action came from, with a '# main' comment. Sanitized the VIRTUAL_ENV write to $GITHUB_ENV using printf | tr -d '\n\r' and quoted "$GITHUB_ENV".

