<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-linux/v20261130-235633

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-linux/v20261130-235633** was hardened automatically. 1 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml uses another action by branch name instead of a fixed 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/setup-nvidia@main`. Because `main` can change, whatever is pushed to that branch will run in this action.

Locations:

- `action.yml:90`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses

**Notes:**

Pinned pytorch/test-infra/.github/actions/setup-nvidia, which was on @main, to bd5e508b2d5c4c38dceab9355b05946193abc108 with a '# main' comment. That SHA is the upstream_commit this mirror version (v20261130-235633) was built from, and setup-nvidia is in the same repo, so I used it instead of looking up main's current SHA. This keeps setup-nvidia at the same code as the rest of this release. Nothing has been run to test the change.

### Iteration 2

**Fixes applied:** github-env-injection

**Notes:**

In action.yml, the 'Setup useful environment variables' step now strips newlines from RUNNER_ARTIFACT_DIR, RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR before writing them to $GITHUB_ENV. It uses printf '%s' ... | tr -d '\n\r' on each, assigned on its own line. The directory creation and cleanup logic is unchanged. No tests were run.

