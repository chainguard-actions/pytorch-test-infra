<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-linux/v20261118-220128

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-linux/v20261118-220128** was hardened automatically. 1 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

The composite action step pulls in a reusable action by branch name instead of a full 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/setup-nvidia@main`. Anyone who can push to that branch changes the code this action runs. Pin it to a commit SHA, e.g. `@<40-hex-sha> # main`.

Locations:

- `action.yml:82`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses

**Notes:**

Pinned pytorch/test-infra/.github/actions/setup-nvidia@main to the full commit SHA bd1d492a2fc0fbc2310fe4ebc4c4250abdbbf25c (# main). That is upstream_commit, the commit this version was built from, so setup-nvidia now matches the snapshot this action came from. Current main is 4fb10c14e852de185afae6dc3584bb720ab1a074, but I didn't use it because it's newer than that snapshot. Nothing was run or tested after the edit.

### Iteration 2

**Fixes applied:** github-env-injection

**Notes:**

In the 'Setup useful environment variables' step, RUNNER_ARTIFACT_DIR, RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR (all built from RUNNER_TEMP) now go through printf '%s' | tr -d '\n\r' before being written to $GITHUB_ENV. Directory creation is unchanged.

