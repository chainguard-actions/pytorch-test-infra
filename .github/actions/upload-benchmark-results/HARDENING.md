<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261130-212134

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261130-212134** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has composite steps that reference actions by a mutable branch instead of a full 40-character commit SHA: 'uses: pytorch/test-infra/.github/actions/setup-uv@main' and 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main'. If the main branch changes, different code runs in this action. Pin both to a commit SHA.

Locations:

- `action.yml:31`
- `action.yml:118`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses

**Notes:**

In action.yml, I pinned both composite sub-actions to commit c05dc9503a392b50725d43ce67c317224d786be6 of pytorch/test-infra, labelled '# v20261130-212134'. The sub-actions are pytorch/test-infra/.github/actions/setup-uv and pytorch/test-infra/.github/actions/get-workflow-job-id. That commit is the one this version was built from, and lookup_action_sha confirmed it exists. Pinning there keeps the sub-actions in step with this release instead of whatever main has now. A search found no other uses: lines pointing at a branch or tag. Nothing was run to test the change.

