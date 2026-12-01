<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-linux/v20261103-202628

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-linux/v20261103-202628** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

A composite step references an action by a branch name instead of a full 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/setup-nvidia@main`. Anyone who can push to that branch changes the code this action runs. Pin it to a commit SHA.

Locations:

- `action.yml:90`

### github-env-injection (severity: high)

The step 'Setup useful environment variables' writes values built from the inherited env var RUNNER_TEMP to $GITHUB_ENV without first stripping newlines with `printf '%s' ... | tr -d '\n\r'`. Example: `RUNNER_ARTIFACT_DIR="${RUNNER_TEMP}/artifacts"` followed by `echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}"`. RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR are written the same way. RUNNER_TEMP is normally set by the runner, so this is low risk in practice. It still fails this check, which treats any env var the script reads but doesn't set itself as untrusted.

Locations:

- `action.yml:68`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

I pinned `pytorch/test-infra/.github/actions/setup-nvidia` to e9b5b0a4c36ebfde49dec880ae77705038009471. That is the upstream_commit this action was built from, in the same repository, so the sub-action now matches this release. I took the SHA from the request; I did not call lookup_action_sha. In 'Setup useful environment variables', RUNNER_TEMP is now cleaned once with printf/tr -d '\n\r'. Each of the three directory values is cleaned again with printf/tr where it is written to GITHUB_ENV. The directory paths and behaviour are unchanged.

