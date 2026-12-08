<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-windows/v20261208-132919

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-windows/v20261208-132919** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Setup useful environment variables' writes values built from the inherited process env var RUNNER_TEMP to $GITHUB_ENV without first running them through `printf '%s' ... | tr -d '\n\r'`. The lines are `echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}"` and `echo "RUNNER_TEST_RESULTS_DIR=${RUNNER_TEST_RESULTS_DIR}" >> "${GITHUB_ENV}"`. RUNNER_TEMP is read, not set, inside this script, so under rule (e) it counts as workflow-controlled. A value containing a newline could inject extra environment variables.

Locations:

- `action.yml:60`
- `action.yml:64`

### script-injection (severity: high)

Rule (b): step 'Setup useful environment variables' expands an inherited env var without double quotes inside command substitution: `RUNNER_ARTIFACT_DIR="$(cygpath ${RUNNER_TEMP})/artifacts"`. Quote it as `cygpath "${RUNNER_TEMP}"`.

Locations:

- `action.yml:58`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, script-injection

**Notes:**

Fixed both findings in the 'Setup useful environment variables' step of action.yml. RUNNER_TEMP is now double-quoted when passed to cygpath. The cygpath call now runs in its own assignment, so if it fails the step still stops under errexit as before. Before each value is written to $GITHUB_ENV, it now goes through printf '%s' | tr -d '\n\r' to remove newlines. The variable values and directory paths are the same as upstream's. Nothing was run to test the change.

