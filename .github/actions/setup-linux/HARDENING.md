<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-linux/v20261118-220128

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-linux/v20261118-220128** was hardened automatically. 1 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

A composite step pins its action to a branch, not to a 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/setup-nvidia@main`. Anyone who can push to that branch controls the code this step runs. Pin it to a full commit SHA and keep the version in a comment.

Locations:

- `action.yml:90`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses

**Notes:**

Pinned pytorch/test-infra/.github/actions/setup-nvidia@main to bd1d492a2fc0fbc2310fe4ebc4c4250abdbbf25c (# main), the upstream_commit from the request. That is the same test-infra commit this setup-linux version comes from, so setup-nvidia now matches the rest of this release.

### Iteration 2

**Fixes applied:** github-env-injection

**Notes:**

In the 'Setup useful environment variables' step of action.yml, newlines and carriage returns are now stripped from RUNNER_ARTIFACT_DIR, RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR before they are written to $GITHUB_ENV, using printf | tr -d '\n\r'. Each written value is the same as before unless it contains a newline. Nothing has been run or re-scanned to confirm the finding is cleared.

