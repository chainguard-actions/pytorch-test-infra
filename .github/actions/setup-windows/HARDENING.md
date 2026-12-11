<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-windows/v20261211-003156

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-windows/v20261211-003156** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Setup useful environment variables' builds RUNNER_ARTIFACT_DIR and RUNNER_TEST_RESULTS_DIR from the inherited process env var RUNNER_TEMP, which this script reads but does not set. It writes both values to $GITHUB_ENV with no sanitization (printf '%s' ... | tr -d '\n\r'): echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}" and echo "RUNNER_TEST_RESULTS_DIR=${RUNNER_TEST_RESULTS_DIR}" >> "${GITHUB_ENV}". This matches case (e), forwarding an inherited env var without sanitization.

Locations:

- `action.yml:59`
- `action.yml:63`

### script-injection (severity: high)

Rule (b), unquoted shell variable expansion. In step 'Setup useful environment variables', the inherited env var RUNNER_TEMP is expanded without quotes inside a command substitution: RUNNER_ARTIFACT_DIR="$(cygpath ${RUNNER_TEMP})/artifacts". It should be quoted, e.g. cygpath "${RUNNER_TEMP}".

Locations:

- `action.yml:57`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, script-injection

**Notes:**

Both fixes are in the 'Setup useful environment variables' step of action.yml. I haven't run the action to test them.

- script-injection: `${RUNNER_TEMP}` is now quoted where it is passed to cygpath. If cygpath fails, the step still stops, as before.
- github-env-injection: before each value is written to $GITHUB_ENV, newlines and carriage returns are stripped with `printf '%s' ... | tr -d '\n\r'`. This applies to RUNNER_ARTIFACT_DIR and RUNNER_TEST_RESULTS_DIR.

The directories are still created at the same paths as upstream. Nothing else in the file changed.

