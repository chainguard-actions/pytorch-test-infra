<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-windows/v20261208-223425

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-windows/v20261208-223425** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Setup useful environment variables' writes values built from the inherited process env var RUNNER_TEMP to $GITHUB_ENV without sanitizing them first: echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}" and echo "RUNNER_TEST_RESULTS_DIR=${RUNNER_TEST_RESULTS_DIR}" >> "${GITHUB_ENV}". RUNNER_TEMP is not set inside this run: script, so this check treats it as workflow-controlled. The required printf '%s' ... | tr -d '\n\r' step is missing before each write, so a newline in the value could inject extra environment variables.

Locations:

- `action.yml:60`
- `action.yml:64`

### script-injection (severity: high)

Rule (b): unquoted expansion of an inherited env var in step 'Setup useful environment variables': RUNNER_ARTIFACT_DIR="$(cygpath ${RUNNER_TEMP})/artifacts". Inside the command substitution, ${RUNNER_TEMP} is not double-quoted. It should be written as "$(cygpath "${RUNNER_TEMP}")/artifacts".

Locations:

- `action.yml:58`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, script-injection

**Notes:**

In action.yml, step 'Setup useful environment variables': ${RUNNER_TEMP} inside the cygpath command substitution is now double-quoted. Both values written to $GITHUB_ENV now have newlines stripped first with printf '%s' | tr -d '\n\r'. The cygpath call is still assigned on its own line, so if it fails the step still stops, as it did upstream. I haven't run the changed step to test it.

