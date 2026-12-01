<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-linux/v20261125-223308

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-linux/v20261125-223308** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

The composite action step pins to a branch, not a commit SHA: `uses: pytorch/test-infra/.github/actions/setup-nvidia@main`. If that branch changes, the code this action runs changes with it. Pin it to a full 40-character commit SHA.

Locations:

- `action.yml:90`

### github-env-injection (severity: high)

The 'Setup useful environment variables' step builds values from the inherited process env var RUNNER_TEMP and writes them to $GITHUB_ENV without sanitizing them first. The lines are `echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}"`, plus the same pattern for RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR. RUNNER_TEMP is not set inside the script, so the check treats it as workflow-controlled for a composite action. Pass each value through `printf '%s' ... | tr -d '\n\r'` right before the write.

Locations:

- `action.yml:66`
- `action.yml:71`
- `action.yml:76`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Both findings are fixed in action.yml. I haven't run the action to test the changes.

1. **unpinned-uses:** `pytorch/test-infra/.github/actions/setup-nvidia@main` now points at commit d50cbade0e174f113111122f50b7a814b9b4c61d, with a comment noting it came from main. That commit is the one upstream built this release from, and I confirmed it exists with lookup_action_sha. Because setup-nvidia lives in the same pytorch/test-infra repo, this keeps it on the same version as the rest of the action, not whatever main has moved to since.

2. **github-env-injection:** Before each of the three writes to $GITHUB_ENV (RUNNER_ARTIFACT_DIR, RUNNER_TEST_RESULTS_DIR, RUNNER_DOCS_DIR), the value now goes through `printf '%s' ... | tr -d '\n\r'`, which strips newlines and carriage returns. The rm/mkdir steps before each write are unchanged.

