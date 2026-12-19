<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-linux/v20261219-021841

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-linux/v20261219-021841** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has a composite step that points `uses:` at a branch name instead of a full commit SHA: `uses: pytorch/test-infra/.github/actions/setup-nvidia@main`. Anyone who can push to that branch can change the code this step runs. Pin it to a 40-character commit SHA.

Locations:

- `action.yml:94`

### github-env-injection (severity: high)

The step 'Setup useful environment variables' writes values built from the inherited env var RUNNER_TEMP to $GITHUB_ENV without stripping newlines. The script does not set RUNNER_TEMP itself, so the calling workflow controls it. The lines are: `echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}"`, the same for RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR, each built as "${RUNNER_TEMP}/...". Before each write, run the value through `printf '%s' "$VAR" | tr -d '\n\r'`.

Locations:

- `action.yml:67`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned pytorch/test-infra/.github/actions/setup-nvidia to commit e49e3d24fdbb41217036a885c22f9519065dec5c (# main), the commit this mirror version was built from. The 'Setup useful environment variables' step now passes RUNNER_ARTIFACT_DIR, RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR through printf '%s' | tr -d '\n\r' before writing them to $GITHUB_ENV. No other behaviour changed.

