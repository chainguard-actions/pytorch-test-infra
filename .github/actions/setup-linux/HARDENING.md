<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-linux/v20261215-021312

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-linux/v20261215-021312** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

The composite step points to a branch, not a full 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/setup-nvidia@main`. Whoever controls that branch can change the code this action runs. Pin it to a commit SHA.

Locations:

- `action.yml:90`

### github-env-injection (severity: high)

In the 'Setup useful environment variables' step, RUNNER_ARTIFACT_DIR, RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR are built from the inherited env var RUNNER_TEMP, which this run script does not set. They are then written to $GITHUB_ENV without the `printf '%s' ... | tr -d '\n\r'` sanitization step, e.g. `echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}"`. Under this check's rule (e), a composite action's inherited env vars count as workflow-controlled. This is a strict reading: RUNNER_TEMP is normally set by the runner, but the check still requires sanitizing it before the write.

Locations:

- `action.yml:66`
- `action.yml:71`
- `action.yml:76`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned pytorch/test-infra/.github/actions/setup-nvidia to the upstream commit this version was built from, ea70af48484d8014dbd54545d7984c0ebeb1ecbd, with a '# main' comment. I confirmed the SHA exists using lookup_action_sha. The step that writes RUNNER_ARTIFACT_DIR, RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR to $GITHUB_ENV now strips newlines from each value first, using printf '%s' ... | tr -d '\n\r'. The directory creation and cleanup still use the original variables. All changes are in action.yml and have not been run.

