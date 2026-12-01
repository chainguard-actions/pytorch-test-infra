<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-windows/v20261130-221525

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-windows/v20261130-221525** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Setup useful environment variables' writes values built from the inherited process env var RUNNER_TEMP to $GITHUB_ENV without sanitizing them first: echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}" and echo "RUNNER_TEST_RESULTS_DIR=${RUNNER_TEST_RESULTS_DIR}" >> "${GITHUB_ENV}". The script does not set RUNNER_TEMP, so for a composite action it counts as workflow-controlled. Pass each value through printf '%s' ... | tr -d '\n\r' right before the write.

Locations:

- `action.yml:64`

### script-injection (severity: high)

Rule (b): unquoted shell variable expansion in step 'Setup useful environment variables': RUNNER_ARTIFACT_DIR="$(cygpath ${RUNNER_TEMP})/artifacts". The script uses the inherited env var RUNNER_TEMP inside a command substitution without quotes. Change it to "$(cygpath "${RUNNER_TEMP}")/artifacts".

Locations:

- `action.yml:62`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, script-injection

**Notes:**

Both fixes are in the 'Setup useful environment variables' step of action.yml.
- script-injection: added quotes around ${RUNNER_TEMP} where it is passed to cygpath.
- github-env-injection: RUNNER_ARTIFACT_DIR and RUNNER_TEST_RESULTS_DIR now have newlines and carriage returns stripped with printf '%s' | tr -d '\n\r' just before they are written to $GITHUB_ENV.
The step's directories, values and behaviour are otherwise the same as upstream. I haven't run the action to confirm this.

