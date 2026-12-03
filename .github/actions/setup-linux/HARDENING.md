<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-linux/v20261103-202628

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-linux/v20261103-202628** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

A composite step uses a branch ref instead of a full commit SHA: `uses: pytorch/test-infra/.github/actions/setup-nvidia@main`. Whoever controls the `main` branch decides what code runs in this step. Pin it to a 40-character commit SHA.

Locations:

- `action.yml:91`

### github-env-injection (severity: high)

The step 'Setup useful environment variables' writes values built from the inherited process env var RUNNER_TEMP to $GITHUB_ENV without first removing newlines (`printf '%s' ... | tr -d '\n\r'`). RUNNER_TEMP is not set by this run: script. The affected lines are `echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}"` and the matching writes for RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR. Each value should be passed through the tr -d newline filter before it is written.

Locations:

- `action.yml:66`
- `action.yml:71`
- `action.yml:76`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned pytorch/test-infra/.github/actions/setup-nvidia from @main to the upstream commit e9b5b0a4c36ebfde49dec880ae77705038009471 (# v20261103-202628), the same commit this action version was built from, which keeps the two consistent. In 'Setup useful environment variables', RUNNER_ARTIFACT_DIR, RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR each pass through printf '%s' | tr -d '\n\r' before being written to $GITHUB_ENV; the rm/mkdir lines are unchanged. The edited action was not run or tested.

