<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-windows/v20261217-001248

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-windows/v20261217-001248** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Setup useful environment variables' writes values built from the inherited process env var RUNNER_TEMP to $GITHUB_ENV without sanitizing them first. RUNNER_TEMP is not set by this script, and a composite action inherits its env from the calling workflow, so this check treats it as untrusted. Line 59: echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}". Line 63: echo "RUNNER_TEST_RESULTS_DIR=${RUNNER_TEST_RESULTS_DIR}" >> "${GITHUB_ENV}". Fix: strip newlines from each value just before the write, e.g. safe=$(printf '%s' "$RUNNER_ARTIFACT_DIR" | tr -d '\n\r').

Locations:

- `action.yml:59`
- `action.yml:63`

### script-injection (severity: high)

Sub-rule (b) (unquoted expansion): in step 'Setup useful environment variables', the inherited env var RUNNER_TEMP is passed to cygpath without quotes inside a command substitution: RUNNER_ARTIFACT_DIR="$(cygpath ${RUNNER_TEMP})/artifacts". The outer double quotes do not protect the expansion inside $(...). Fix: quote it as "$(cygpath "${RUNNER_TEMP}")/artifacts".

Locations:

- `action.yml:57`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, script-injection

**Notes:**

In action.yml, step 'Setup useful environment variables': RUNNER_TEMP is now quoted inside the cygpath command substitution. RUNNER_ARTIFACT_DIR and RUNNER_TEST_RESULTS_DIR have newlines and carriage returns stripped before they are written to $GITHUB_ENV. Nothing else changed. I made no test run.

