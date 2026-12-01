<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-linux/v20261119-192116

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-linux/v20261119-192116** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has a composite step that points `uses:` at a branch instead of a full 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/setup-nvidia@main`. Whatever is pushed to that branch runs in this action. Pin it to a commit SHA.

Locations:

- `action.yml:90`

### github-env-injection (severity: high)

The 'Setup useful environment variables' step builds RUNNER_ARTIFACT_DIR, RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR from the inherited env var RUNNER_TEMP. This script does not set RUNNER_TEMP, so under this check it counts as workflow-controlled. Each value is written to $GITHUB_ENV without the `printf '%s' ... | tr -d '\n\r'` step first, e.g. `echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}"`. A newline in the value could inject extra environment variables. Strip newlines before each write.

Locations:

- `action.yml:66`
- `action.yml:71`
- `action.yml:76`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Both findings are fixed in action.yml. I haven't run the action to test the changes.

1. Unpinned action: the nested `pytorch/test-infra/.github/actions/setup-nvidia@main` reference now points at the full commit 7f4a746b35c7ac614b8dbfe3eb8a4e25fd23b3a4. That is the same upstream commit this release was built from, so setup-nvidia now matches this release instead of following whatever lands on `main`. I took that SHA from the request and did not look up where `main` points today.

2. Environment-file injection: in the 'Setup useful environment variables' step, RUNNER_ARTIFACT_DIR, RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR now have newlines stripped (`printf '%s' ... | tr -d '\n\r'`) before each is written to $GITHUB_ENV. The directories are still created and cleaned up at the same paths as before.

