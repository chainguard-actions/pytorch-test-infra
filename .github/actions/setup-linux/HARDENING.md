<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-linux/v20261119-192116

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-linux/v20261119-192116** was hardened automatically. 1 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

A composite step points at a branch instead of a full 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/setup-nvidia@main`. Anyone who can push to that branch can change the code this action runs. Pin it to a commit SHA and keep the branch or tag name in a trailing comment.

Locations:

- `action.yml:90`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses

**Notes:**

Pinned pytorch/test-infra/.github/actions/setup-nvidia from @main to the upstream commit 7f4a746b35c7ac614b8dbfe3eb8a4e25fd23b3a4 (the same test-infra commit this setup-linux version was built from), keeping '# main' as a trailing comment.

### Iteration 2

**Fixes applied:** github-env-injection

**Notes:**

In action.yml, the 'Setup useful environment variables' step now strips newlines and carriage returns from RUNNER_ARTIFACT_DIR, RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR before writing each one to $GITHUB_ENV. It uses safe=$(printf '%s' "$VAR" | tr -d '\n\r'). Nothing else changed: the directories are still created and cleaned up the same way. No tests were run.

