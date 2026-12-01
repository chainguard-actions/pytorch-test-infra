<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-linux/v20261103-202628

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-linux/v20261103-202628** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

The composite action step uses a branch ref instead of a full 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/setup-nvidia@main`. Anyone who can push to that branch can change the code this action runs.

Locations:

- `action.yml:86`

### github-env-injection (severity: high)

The 'Setup useful environment variables' step writes values built from the inherited process env var RUNNER_TEMP to $GITHUB_ENV, and nothing strips newlines first. The lines are `echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}"` and the matching RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR writes. RUNNER_TEMP is not set inside this script, so the composite action inherits it from the calling environment. The value should go through `printf '%s' ... | tr -d '\n\r'` before each write.

Locations:

- `action.yml:63`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned pytorch/test-infra/.github/actions/setup-nvidia from @main to the upstream commit this release was built from (e9b5b0a4c36ebfde49dec880ae77705038009471), so it matches the setup-linux snapshot. Current main is 0cb09fefe9296417b87227ed383fe47462480bf6. In 'Setup useful environment variables', each value written to $GITHUB_ENV (RUNNER_ARTIFACT_DIR, RUNNER_TEST_RESULTS_DIR, RUNNER_DOCS_DIR) now goes through printf '%s' | tr -d '\n\r' before the write. The directory creation and removal logic is unchanged.

