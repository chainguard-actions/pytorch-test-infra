<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261219-021841

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261219-021841** was hardened automatically. 1 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has composite steps that reference actions by the mutable branch ref @main instead of a full 40-character commit SHA: 'uses: pytorch/test-infra/.github/actions/setup-uv@main' (line 31) and 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main' (line 115).

Locations:

- `action.yml:31`
- `action.yml:115`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses

**Notes:**

Pinned both `uses:` references in action.yml, setup-uv (line 31) and get-workflow-job-id (line 115), to the full commit SHA e49e3d24fdbb41217036a885c22f9519065dec5c with a '# main' comment. This is the upstream pytorch/test-infra commit this mirror version was built from, and lookup_action_sha returned the same SHA. Using it keeps the two sub-actions in step with the rest of the action instead of tracking the moving main branch. Nothing was run to test the change.

### Iteration 2

**Fixes applied:** github-env-injection

**Notes:**

In action.yml 'Install dependencies' step, the VIRTUAL_ENV value derived from RUNNER_TEMP is now stripped of newlines/carriage returns (printf '%s' ... | tr -d '\n\r') before being written to the quoted "$GITHUB_ENV". No other behavior changed.

