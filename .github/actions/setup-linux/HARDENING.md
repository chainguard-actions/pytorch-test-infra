<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-linux/v20261125-022556

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-linux/v20261125-022556** was hardened automatically. 1 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

A composite step uses an action by branch name instead of a full 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/setup-nvidia@main`. Anyone who can push to that branch can change the code this action runs.

Locations:

- `action.yml:90`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses

**Notes:**

Pinned pytorch/test-infra/.github/actions/setup-nvidia from @main to the upstream commit 13fc79c71b9a7c86a46d898782991a6418778f0b (the upstream_commit this mirror version was built from), keeping a '# main' comment.

### Iteration 2

**Fixes applied:** github-env-injection

**Notes:**

In action.yml, the 'Setup useful environment variables' step now strips newline and carriage-return characters from RUNNER_ARTIFACT_DIR, RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR before writing them to $GITHUB_ENV. It does this with printf '%s' | tr -d '\n\r'. Each value is a plain string built in the script from RUNNER_TEMP, so cleaning it can't hide a command failure. The directory creation and cleanup work as before. Nothing else was changed, and no test was run.

