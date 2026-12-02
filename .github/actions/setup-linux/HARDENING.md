<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-linux/v20261118-220128

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-linux/v20261118-220128** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has a composite step that points at a branch instead of a full 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/setup-nvidia@main`. Anyone who can push to that branch can change the code this step runs.

Locations:

- `action.yml:90`

### github-env-injection (severity: high)

Step 'Setup useful environment variables' writes RUNNER_ARTIFACT_DIR, RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR to $GITHUB_ENV, e.g. `echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}"`. All three are built from the inherited process env var ${RUNNER_TEMP}, which this script does not set, and the value is not passed through `printf '%s' ... | tr -d '\n\r'` before the write. The check counts any inherited env var in a composite action as workflow-controlled.

Locations:

- `action.yml:66`
- `action.yml:71`
- `action.yml:76`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned the setup-nvidia step to bd1d492a2fc0fbc2310fe4ebc4c4250abdbbf25c. This is the upstream commit this mirror version was built from, in the same pytorch/test-infra repo. The old ref was @main and the comment keeps that label. In 'Setup useful environment variables', each of RUNNER_ARTIFACT_DIR, RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR now has newlines stripped (printf '%s' ... | tr -d '\n\r') before it is written to $GITHUB_ENV. The directories are still created the same way, and the action was not run to test these edits.

