<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-linux/v20261103-202628

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-linux/v20261103-202628** was hardened automatically. 1 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml uses a composite step pinned to a mutable branch ref rather than a 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/setup-nvidia@main`. Pin it to a full commit SHA.

Locations:

- `action.yml:90`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses

**Notes:**

Pinned pytorch/test-infra/.github/actions/setup-nvidia from @main to commit e9b5b0a4c36ebfde49dec880ae77705038009471, the upstream commit this version was built from, so setup-nvidia matches the setup-linux release. lookup_action_sha confirmed that SHA exists in pytorch/test-infra. Kept a '# main' comment to show the original ref.

### Iteration 2

**Fixes applied:** github-env-injection

**Notes:**

In action.yml's 'Setup useful environment variables' step, RUNNER_ARTIFACT_DIR, RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR are each passed through printf '%s' | tr -d '\n\r' before being written to $GITHUB_ENV. Directory creation and cleanup still use the unchanged variables, as upstream. The cleaning step can't fail, so it doesn't hide any errors.

