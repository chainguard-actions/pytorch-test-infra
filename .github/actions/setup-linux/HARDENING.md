<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-linux/v20261125-022556

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-linux/v20261125-022556** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

The composite action step pins a branch instead of a full 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/setup-nvidia@main`. Anyone who can push to that branch controls the code this action runs.

Locations:

- `action.yml:90`

### github-env-injection (severity: high)

The 'Setup useful environment variables' step writes values built from the inherited process env var RUNNER_TEMP to $GITHUB_ENV without first running `printf '%s' ... | tr -d '\n\r'`. RUNNER_TEMP is not set inside this run block, so the check treats it as workflow-controlled. The affected lines are `echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}"`, plus the RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR writes. A value containing a newline could inject extra environment variables.

Locations:

- `action.yml:66`
- `action.yml:71`
- `action.yml:76`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

I fixed both findings in action.yml. Nothing has been run or tested.

1. unpinned-uses: The step `pytorch/test-infra/.github/actions/setup-nvidia@main` now points at the full commit SHA 13fc79c71b9a7c86a46d898782991a6418778f0b, with a `# main` comment. That is the upstream commit this mirror was built from, taken from the request; I did not look up the SHA. Upstream followed main, so the pinned copy of setup-nvidia won't pick up later changes.

2. github-env-injection: In 'Setup useful environment variables', RUNNER_TEMP now has newlines and carriage returns stripped (`printf '%s' | tr -d '\n\r'`) before the three directory paths are built from it. Each path is also sanitized again just before it is written to $GITHUB_ENV, so the writes for RUNNER_ARTIFACT_DIR, RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR only ever write cleaned values. For a normal runner path the behaviour is unchanged.

