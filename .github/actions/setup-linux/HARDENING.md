<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-linux/v20261208-132919

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-linux/v20261208-132919** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

The composite step uses a branch ref instead of a full commit SHA: `uses: pytorch/test-infra/.github/actions/setup-nvidia@main`. Whoever controls that branch can change the code this action runs. Pin it to a 40-character commit SHA.

Locations:

- `action.yml:90`

### github-env-injection (severity: high)

The 'Setup useful environment variables' step builds RUNNER_ARTIFACT_DIR, RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR from the inherited env var ${RUNNER_TEMP}. The script reads RUNNER_TEMP but does not set it. It then writes the values to $GITHUB_ENV without first running `printf '%s' ... | tr -d '\n\r'` (e.g. `echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}"`). Under rule (e), this counts as forwarding an inherited env var unsanitized. Sanitize each value right before the write.

Locations:

- `action.yml:66`
- `action.yml:71`
- `action.yml:76`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

I fixed both findings in hardened/action/action.yml. Nothing has been run or tested.

1. unpinned-uses: The step `pytorch/test-infra/.github/actions/setup-nvidia@main` now points to the full commit 485af213861f9c37024e9ce8e83b684943bbd0f1. That is the commit this version (v20261208-132919) was built from, and lookup_action_sha confirmed it. A trailing comment keeps the original `main` for readability. The pinned code is whatever setup-nvidia looked like at that commit, not the current `main` branch.

2. github-env-injection: In the 'Setup useful environment variables' step, RUNNER_ARTIFACT_DIR, RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR are now cleaned with `printf '%s' ... | tr -d '\n\r'` right before each is written to $GITHUB_ENV. The directory setup (`rm -rf`, `mkdir -p`) is unchanged.

