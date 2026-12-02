<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-linux/v20261125-223308

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-linux/v20261125-223308** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

The composite step points at a branch instead of a full 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/setup-nvidia@main`. Whoever controls that branch can change the code this action runs. Pin it to a commit SHA.

Locations:

- `action.yml:82`

### github-env-injection (severity: high)

The 'Setup useful environment variables' step builds RUNNER_ARTIFACT_DIR, RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR from the inherited process variable ${RUNNER_TEMP}. The script reads this variable but does not set it, so this check treats it as controlled by the calling workflow. The values are written to $GITHUB_ENV without first running them through `printf '%s' ... | tr -d '\n\r'` (e.g. `echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}"`). A newline in the value would let it add extra environment variables.

Locations:

- `action.yml:63`
- `action.yml:68`
- `action.yml:73`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Both findings are fixed in action.yml. Nothing was run or tested.

- unpinned-uses: `pytorch/test-infra/.github/actions/setup-nvidia@main` now points to d50cbade0e174f113111122f50b7a814b9b4c61d with a `# main` comment. That is the commit this mirror version was built from (upstream_commit), not the current tip of main. I checked that the SHA resolves with lookup_action_sha.
- github-env-injection: before RUNNER_ARTIFACT_DIR, RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR are written to $GITHUB_ENV, each value now goes through `printf '%s' ... | tr -d '\n\r'` to remove newlines. The rm and mkdir commands still use the original values.

