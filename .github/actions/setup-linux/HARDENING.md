<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-linux/v20261223-191820

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-linux/v20261223-191820** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

A composite step uses an action by branch name instead of a full 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/setup-nvidia@main`. Whoever controls the `main` branch can change the code this step runs. Pin it to a commit SHA.

Locations:

- `action.yml:90`

### github-env-injection (severity: high)

The step 'Setup useful environment variables' writes values built from the inherited process env var RUNNER_TEMP to $GITHUB_ENV without stripping newlines first. Lines like RUNNER_ARTIFACT_DIR="${RUNNER_TEMP}/artifacts" are followed by echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}", and the same pattern is used for RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR. The script reads RUNNER_TEMP rather than setting it, so under this check it counts as workflow-controlled. Run printf '%s' ... | tr -d '\n\r' on each value before writing it.

Locations:

- `action.yml:66`
- `action.yml:71`
- `action.yml:76`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned pytorch/test-infra/.github/actions/setup-nvidia to f2fdb6c091426b150006c620ec46df6d1c252e55. That is the upstream commit this mirror version (v20261223-191820) was built from, and I checked it with lookup_action_sha. I left a '# main' comment so the original ref is still visible. In 'Setup useful environment variables', RUNNER_TEMP and each of RUNNER_ARTIFACT_DIR, RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR now go through printf '%s' | tr -d '\n\r' before being written to GITHUB_ENV. The directory paths only change if they contained newlines. I haven't run the action after these edits.

