<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261125-022556

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261125-022556** was hardened automatically. 1 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has composite steps that point to a branch instead of a full 40-character commit SHA: 'uses: pytorch/test-infra/.github/actions/setup-uv@main' and 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main'. Anyone who can push to main in that repository can change the code these steps run. Pin both to a commit SHA.

Locations:

- `action.yml:31`
- `action.yml:115`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses

**Notes:**

Pinned pytorch/test-infra/.github/actions/setup-uv and get-workflow-job-id from @main to 13fc79c71b9a7c86a46d898782991a6418778f0b (the upstream commit for this release, verified via lookup_action_sha), with a '# main' comment.

### Iteration 2

**Fixes applied:** github-env-injection

**Notes:**

In the 'Install dependencies' step of action.yml, the VIRTUAL_ENV path is now passed through tr -d '\n\r' before it is written to $GITHUB_ENV, and $GITHUB_ENV is now quoted. The value and how the step behaves are unchanged.

