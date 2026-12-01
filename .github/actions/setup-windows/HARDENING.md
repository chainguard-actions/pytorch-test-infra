<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-windows/v20261130-201607

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-windows/v20261130-201607** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Setup useful environment variables' writes values built from the inherited process env var RUNNER_TEMP to $GITHUB_ENV without the sanitization step: `echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}"` (line 59) and `echo "RUNNER_TEST_RESULTS_DIR=${RUNNER_TEST_RESULTS_DIR}" >> "${GITHUB_ENV}"` (line 63). RUNNER_TEMP is read from the environment, not set by this script, so this check treats it as untrusted. Fix: before each write, sanitize the value with `printf '%s' "$VAR" | tr -d '\n\r'`.

Locations:

- `action.yml:59`
- `action.yml:63`

### script-injection (severity: high)

Rule (b): an unquoted shell variable expansion of an inherited env var in a composite action run block: `RUNNER_ARTIFACT_DIR="$(cygpath ${RUNNER_TEMP})/artifacts"`. ${RUNNER_TEMP} is not quoted inside the command substitution. Fix: quote it as `cygpath "${RUNNER_TEMP}"`.

Locations:

- `action.yml:57`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, script-injection

**Notes:**

In action.yml 'Setup useful environment variables': quoted ${RUNNER_TEMP} in the cygpath call, and sanitized RUNNER_ARTIFACT_DIR and RUNNER_TEST_RESULTS_DIR with printf '%s' | tr -d '\n\r' before writing to $GITHUB_ENV. mkdir paths and errexit behavior unchanged.

