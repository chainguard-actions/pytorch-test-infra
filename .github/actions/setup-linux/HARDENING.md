<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-linux/v20261125-223308

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-linux/v20261125-223308** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

The composite action step references a branch instead of a full 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/setup-nvidia@main`. Pin it to a commit SHA.

Locations:

- `action.yml:91`

### github-env-injection (severity: high)

The step 'Setup useful environment variables' writes values built from the inherited process env var RUNNER_TEMP to $GITHUB_ENV without first running them through `printf '%s' ... | tr -d '\n\r'`. The writes are `echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}"`, the same pattern for RUNNER_TEST_RESULTS_DIR and the same pattern for RUNNER_DOCS_DIR. RUNNER_TEMP is not set inside this run: script, so under this check it counts as untrusted. Strip newlines and carriage returns from each value before writing it.

Locations:

- `action.yml:69`
- `action.yml:74`
- `action.yml:79`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned pytorch/test-infra/.github/actions/setup-nvidia to d50cbade0e174f113111122f50b7a814b9b4c61d, the upstream commit this mirror was built from, and kept '# main' as a comment. I used that commit rather than looking up the current tip of main, so the sub-action matches this exact release. In 'Setup useful environment variables', each of the three GITHUB_ENV writes (RUNNER_ARTIFACT_DIR, RUNNER_TEST_RESULTS_DIR, RUNNER_DOCS_DIR) now removes newlines and carriage returns with printf '%s' | tr -d '\n\r' before writing. Nothing else in the step changed. I haven't run the action to test these changes.

