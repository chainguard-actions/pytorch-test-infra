<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-linux/v20261119-192116

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-linux/v20261119-192116** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml references a composite action by a mutable branch ref instead of a full 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/setup-nvidia@main`. Pin it to a commit SHA, e.g. `pytorch/test-infra/.github/actions/setup-nvidia@<40-hex-sha> # main`.

Locations:

- `action.yml:90`

### github-env-injection (severity: high)

The step 'Setup useful environment variables' builds RUNNER_ARTIFACT_DIR, RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR from the inherited process env var RUNNER_TEMP, which this script does not set. It then writes each one to $GITHUB_ENV with no sanitization, e.g. `echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}"`. The check counts any env var a composite action inherits as workflow-controlled. Strip newlines first, e.g. `safe=$(printf '%s' "$RUNNER_ARTIFACT_DIR" | tr -d '\n\r')`, and write `$safe`.

Locations:

- `action.yml:67`
- `action.yml:72`
- `action.yml:77`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned the setup-nvidia sub-action to pytorch/test-infra@7f4a746b35c7ac614b8dbfe3eb8a4e25fd23b3a4 (# main). I used the upstream commit this mirror version was built from instead of whatever 'main' points to now, so the sub-action matches this release. In the 'Setup useful environment variables' step, each of RUNNER_ARTIFACT_DIR, RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR now has newlines and carriage returns stripped (printf '%s' | tr -d '\n\r') before it is written to $GITHUB_ENV. The variables used for rm and mkdir are unchanged. Nothing was tested or run.

