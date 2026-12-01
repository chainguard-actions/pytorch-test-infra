<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261109-192709

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261109-192709** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has composite steps that reference actions by a branch name instead of a full 40-character commit SHA: 'uses: pytorch/test-infra/.github/actions/setup-uv@main' and 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main'. Pin both to a commit SHA.

Locations:

- `action.yml:31`
- `action.yml:113`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses

**Notes:**

I pinned both composite sub-actions in action.yml to commit 0569df511711f70601c984fe3a93dac324afc9ce. They are pytorch/test-infra/.github/actions/setup-uv and get-workflow-job-id, which were referenced as @main. That commit is the upstream_commit this mirror version (v20261109-192709) was built from, and lookup_action_sha confirmed it is a real commit in pytorch/test-infra. Pinning the sub-actions to the same commit as the parent action keeps them matched to it. Each pin has a trailing comment saying which ref it replaces. I made no other changes.

