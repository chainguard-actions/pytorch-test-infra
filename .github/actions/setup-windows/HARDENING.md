<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-windows/v20261203-172100

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-windows/v20261203-172100** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Setup useful environment variables' writes values built from the inherited env var RUNNER_TEMP to $GITHUB_ENV with no sanitization: echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}" and echo "RUNNER_TEST_RESULTS_DIR=${RUNNER_TEST_RESULTS_DIR}" >> "${GITHUB_ENV}". The value comes from process env that this run script did not set, and it never passes through printf '%s' ... | tr -d '\n\r' before the write. A newline in it could inject extra env assignments.

Locations:

- `action.yml:61`
- `action.yml:65`

### script-injection (severity: high)

Rule (b): the inherited env var RUNNER_TEMP is expanded unquoted inside a command substitution: RUNNER_ARTIFACT_DIR="$(cygpath ${RUNNER_TEMP})/artifacts". Write it as "$(cygpath "${RUNNER_TEMP}")/artifacts".

Locations:

- `action.yml:59`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, script-injection

**Notes:**

Both findings are fixed in the 'Setup useful environment variables' step of action.yml.
- script-injection: RUNNER_TEMP is now quoted inside the command substitution: "$(cygpath "${RUNNER_TEMP}")/artifacts".
- github-env-injection: RUNNER_ARTIFACT_DIR and RUNNER_TEST_RESULTS_DIR are each passed through printf '%s' | tr -d '\n\r' right before they are written to $GITHUB_ENV.
The cygpath call is still a plain assignment, so if it fails the step stops, as it did upstream. The mkdir calls still use the unsanitized paths, which is safe because the values are quoted. Nothing was run to test the change.

