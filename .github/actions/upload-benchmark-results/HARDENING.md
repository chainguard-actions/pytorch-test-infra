<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261118-220128

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261118-220128** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has composite steps that reference actions by the mutable branch `@main` instead of a full 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/setup-uv@main` (line 31) and `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main` (line 115). Pin both to a commit SHA.

Locations:

- `action.yml:31`
- `action.yml:115`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses

**Notes:**

Both composite steps in action.yml now use commit bd1d492a2fc0fbc2310fe4ebc4c4250abdbbf25c instead of the moving `@main` branch, with a `# main` comment kept for readability. The two steps are pytorch/test-infra/.github/actions/setup-uv and pytorch/test-infra/.github/actions/get-workflow-job-id. That commit is the upstream_commit this mirror version was built from, so the two sub-actions match this release instead of whatever main currently points to. I confirmed the commit exists in pytorch/test-infra with lookup_action_sha. A search found no other unpinned `uses:` references in the action.

