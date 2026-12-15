<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-windows/v20261215-021312

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-windows/v20261215-021312** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Setup useful environment variables' builds RUNNER_ARTIFACT_DIR and RUNNER_TEST_RESULTS_DIR from the inherited process env var RUNNER_TEMP. This script never sets RUNNER_TEMP. Both values are written to $GITHUB_ENV without the required sanitization (printf '%s' ... | tr -d '\n\r'): echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}" and echo "RUNNER_TEST_RESULTS_DIR=${RUNNER_TEST_RESULTS_DIR}" >> "${GITHUB_ENV}".

Locations:

- `action.yml:59`
- `action.yml:63`

### script-injection (severity: high)

Rule (b): unquoted expansion of the inherited env var RUNNER_TEMP inside command substitution in step 'Setup useful environment variables': RUNNER_ARTIFACT_DIR="$(cygpath ${RUNNER_TEMP})/artifacts". It should be quoted as "$(cygpath "${RUNNER_TEMP}")/artifacts".

Locations:

- `action.yml:57`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, script-injection

**Notes:**

In the 'Setup useful environment variables' step: quoted ${RUNNER_TEMP} in the cygpath command substitution, and RUNNER_ARTIFACT_DIR / RUNNER_TEST_RESULTS_DIR now go through printf '%s' | tr -d '\n\r' before they are written to $GITHUB_ENV. The mkdir calls and the variables themselves are unchanged. The values written are unchanged too, except that any newline or carriage return is removed. Not tested or run here.

