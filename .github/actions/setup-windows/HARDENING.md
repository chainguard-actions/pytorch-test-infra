<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-windows/v20261221-213042

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-windows/v20261221-213042** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Setup useful environment variables' writes values built from the inherited process env var RUNNER_TEMP to $GITHUB_ENV without the sanitization step (printf '%s' ... | tr -d '\n\r'): `echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}"` and `echo "RUNNER_TEST_RESULTS_DIR=${RUNNER_TEST_RESULTS_DIR}" >> "${GITHUB_ENV}"`. This script reads RUNNER_TEMP but does not set it. Under this check, any env var a composite action reads but does not set is treated as workflow-controlled.

Locations:

- `action.yml:58`

### script-injection (severity: high)

Rule (b) violation in step 'Setup useful environment variables': the inherited env var RUNNER_TEMP is expanded without quotes inside a command substitution: `RUNNER_ARTIFACT_DIR="$(cygpath ${RUNNER_TEMP})/artifacts"`. It should be quoted, as in `cygpath "${RUNNER_TEMP}"`.

Locations:

- `action.yml:58`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, script-injection

**Notes:**

In action.yml, step 'Setup useful environment variables': quoted ${RUNNER_TEMP} in the cygpath call, and sanitized RUNNER_ARTIFACT_DIR and RUNNER_TEST_RESULTS_DIR with printf '%s' | tr -d '\n\r' before writing to $GITHUB_ENV. Behavior otherwise unchanged.

