<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261109-192709

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261109-192709** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml points two composite steps at a mutable branch instead of a full 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/setup-uv@main` (Setup uv step) and `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main` (Get workflow job id step). If that branch changes, the new code runs in this action without review.

Locations:

- `action.yml:31`
- `action.yml:121`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses

**Notes:**

Two `uses:` lines in action.yml pointed at the `main` branch: `pytorch/test-infra/.github/actions/setup-uv` and `get-workflow-job-id`. Both now point at commit 0569df511711f70601c984fe3a93dac324afc9ce, with a `# v20261109-192709` comment. I looked up the upstream tag v20261109-192709 and it resolves to that commit, so these sub-actions now run at the same commit as the release this action was built from. Nothing else in the file was changed, and I haven't run the action to test it.

