<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-linux/v20261109-192709

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-linux/v20261109-192709** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

A composite step references an action by a branch, not a full 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/setup-nvidia@main`. Anyone who can push to that branch can change the code this action runs.

Locations:

- `action.yml:90`

### github-env-injection (severity: high)

The 'Setup useful environment variables' step builds values from the inherited process env var RUNNER_TEMP, which this script does not set, and writes them to $GITHUB_ENV without the `printf '%s' ... | tr -d '\n\r'` sanitization step first. The lines are: `echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}"`, the same pattern for RUNNER_TEST_RESULTS_DIR, and the same for RUNNER_DOCS_DIR.

Locations:

- `action.yml:66`
- `action.yml:71`
- `action.yml:76`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned pytorch/test-infra/.github/actions/setup-nvidia to 0569df511711f70601c984fe3a93dac324afc9ce, the upstream commit this mirror version was built from. It is the same repository as the action, so this keeps the two consistent; the `# main` comment shows the original ref. In 'Setup useful environment variables', each directory value now has newlines and carriage returns removed with printf '%s' | tr -d '\n\r' before it is written to $GITHUB_ENV. The values are assigned separately from the sanitizing step, so errexit still stops the step if something fails. Nothing has been run or tested; I only edited the file.

