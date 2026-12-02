<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261125-223308

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261125-223308** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has composite steps that point at a mutable branch instead of a 40-character commit SHA: 'uses: pytorch/test-infra/.github/actions/setup-uv@main' (line 31) and 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main' (line 120). Pin each one to a full commit SHA.

Locations:

- `action.yml:31`
- `action.yml:120`

### github-env-injection (severity: high)

The 'Install dependencies' step writes a value built from the inherited process env var RUNNER_TEMP to $GITHUB_ENV without sanitizing it first: 'echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV'. The script never sets RUNNER_TEMP itself, so under rule (e) it counts as workflow-controlled. Clean the value with printf '%s' ... | tr -d '\n\r' before writing it, and quote "$GITHUB_ENV".

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned both pytorch/test-infra sub-actions (setup-uv and get-workflow-job-id) to d50cbade0e174f113111122f50b7a814b9b4c61d, the upstream commit this version was built from. I checked with lookup_action_sha that the SHA exists. I used it instead of the current main HEAD (415810db...) so the sub-actions come from the same commit as this action. The 'Install dependencies' step now strips \n and \r from the RUNNER_TEMP-derived path before writing VIRTUAL_ENV to $GITHUB_ENV, and "$GITHUB_ENV" is now quoted. Nothing was run to test these changes.

