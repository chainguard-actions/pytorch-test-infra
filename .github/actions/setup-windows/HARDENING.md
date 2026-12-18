<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-windows/v20261218-031306

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-windows/v20261218-031306** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Setup useful environment variables' writes values built from the inherited process env var RUNNER_TEMP to $GITHUB_ENV without the newline-stripping step (printf '%s' ... | tr -d '\n\r'). The script reads RUNNER_TEMP but never sets it, so this check counts it as workflow-controlled. The lines are: echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}" and echo "RUNNER_TEST_RESULTS_DIR=${RUNNER_TEST_RESULTS_DIR}" >> "${GITHUB_ENV}". Both values come from $(cygpath ${RUNNER_TEMP}) and ${RUNNER_TEMP}.

Locations:

- `action.yml:63`

### script-injection (severity: high)

Rule (b), unquoted variable expansion: step 'Setup useful environment variables' passes the inherited env var RUNNER_TEMP to cygpath without quotes. Offending line: RUNNER_ARTIFACT_DIR="$(cygpath ${RUNNER_TEMP})/artifacts". It should be quoted as "${RUNNER_TEMP}".

Locations:

- `action.yml:61`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, script-injection

**Notes:**

In the 'Setup useful environment variables' step: RUNNER_TEMP is now quoted when passed to cygpath, and cygpath's output is stored in its own variable, so a cygpath failure still stops the step under errexit. Both values are now passed through printf '%s' | tr -d '\n\r' before they are written to $GITHUB_ENV. The variable names, the paths and the mkdir calls work as upstream had them. I didn't run the action after the change.

