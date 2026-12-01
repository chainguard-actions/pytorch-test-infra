<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-linux/v20261109-192709

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-linux/v20261109-192709** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

The composite action step pins its action to a branch name, not a 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/setup-nvidia@main`. Whoever controls that branch can change the code this action runs.

Locations:

- `action.yml:90`

### github-env-injection (severity: high)

The 'Setup useful environment variables' step builds values from the inherited process env var RUNNER_TEMP, which the same run block does not set, and writes them to $GITHUB_ENV without the `printf '%s' ... | tr -d '\n\r'` sanitization step. Offending lines: `echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}"`, and the same pattern for RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR. Composite actions inherit env from the calling workflow, so a newline in RUNNER_TEMP could inject extra environment variables.

Locations:

- `action.yml:62`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned pytorch/test-infra/.github/actions/setup-nvidia to 0569df511711f70601c984fe3a93dac324afc9ce (upstream_commit, verified; comment '# main'). In 'Setup useful environment variables', RUNNER_TEMP is now sanitized once via printf '%s' | tr -d '\n\r' into SAFE_RUNNER_TEMP, and all three directory values written to GITHUB_ENV (artifacts, test-results, docs) are built from it.

