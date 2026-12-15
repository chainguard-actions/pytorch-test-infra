<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-windows/v20261214-225716

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-windows/v20261214-225716** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

The 'Setup useful environment variables' step writes values built from the inherited env var RUNNER_TEMP to $GITHUB_ENV without first stripping newlines. The lines are: echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}" and echo "RUNNER_TEST_RESULTS_DIR=${RUNNER_TEST_RESULTS_DIR}" >> "${GITHUB_ENV}". Both values come from RUNNER_TEMP, which this script reads but does not set. Under this check's scope rule, a composite action treats any such env var as workflow-controlled. Fix: run each value through safe=$(printf '%s' "$VAL" | tr -d '\n\r') right before the write.

Locations:

- `action.yml:61`

### script-injection (severity: high)

Rule (b) is violated: an env var the workflow can control is expanded without quotes. The 'Setup useful environment variables' step contains: RUNNER_ARTIFACT_DIR="$(cygpath ${RUNNER_TEMP})/artifacts". Here ${RUNNER_TEMP} inside the command substitution is unquoted, so the shell splits it on spaces and expands glob characters. Fix: write "$(cygpath "${RUNNER_TEMP}")/artifacts".

Locations:

- `action.yml:59`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, script-injection

**Notes:**

In the 'Setup useful environment variables' step of action.yml: ${RUNNER_TEMP} is now quoted inside the cygpath command substitution. RUNNER_ARTIFACT_DIR and RUNNER_TEST_RESULTS_DIR have newlines and carriage returns removed with printf | tr -d '\n\r' just before they are written to $GITHUB_ENV. No other changes. Nothing was run to test this.

