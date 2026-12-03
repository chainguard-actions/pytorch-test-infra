<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-windows/v20261203-022143

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-windows/v20261203-022143** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Setup useful environment variables' writes values built from the inherited process env var RUNNER_TEMP (not set inside this run: script) to $GITHUB_ENV without first passing them through printf '%s' ... | tr -d '\n\r'. The lines are: echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}" and echo "RUNNER_TEST_RESULTS_DIR=${RUNNER_TEST_RESULTS_DIR}" >> "${GITHUB_ENV}". Strip newlines from each value before writing it.

Locations:

- `action.yml:61`
- `action.yml:65`

### script-injection (severity: high)

Rule (b): an inherited env var is expanded without quotes. Step 'Setup useful environment variables' runs: RUNNER_ARTIFACT_DIR="$(cygpath ${RUNNER_TEMP})/artifacts". Inside the command substitution, ${RUNNER_TEMP} has no quotes, so it is split on whitespace and glob-expanded. Use cygpath "${RUNNER_TEMP}".

Locations:

- `action.yml:59`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, script-injection

**Notes:**

In action.yml, step 'Setup useful environment variables': ${RUNNER_TEMP} is now in double quotes inside the cygpath call. Before RUNNER_ARTIFACT_DIR and RUNNER_TEST_RESULTS_DIR are written to $GITHUB_ENV, each now goes through printf '%s' | tr -d '\n\r' to strip newlines. The directories are still created from the original values. Nothing else changed. A failing cygpath still stops the step as it did upstream.

