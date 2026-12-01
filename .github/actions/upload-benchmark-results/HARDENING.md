<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261112-155209

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261112-155209** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has composite steps that reference actions by the mutable branch ref '@main' instead of a full 40-character commit SHA: 'uses: pytorch/test-infra/.github/actions/setup-uv@main' and 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main'. Whoever controls that branch can change the code this action runs.

Locations:

- `action.yml:31`
- `action.yml:115`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses

**Notes:**

In action.yml, the two sub-actions that pointed at the mutable '@main' branch (pytorch/test-infra/.github/actions/setup-uv and get-workflow-job-id) are now pinned to 6f7274a0eff04dd4f8ada574e4e144610cece2c8, with a '# main' comment to show where they came from. That SHA is the upstream commit this mirror version was built from (upstream_commit in the request). I took it from the request and did not check it with lookup_action_sha, because both sub-actions live in the same upstream repo at the same commit. Nothing else in the file was changed.

