<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-windows/v20261219-021841

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-windows/v20261219-021841** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Setup useful environment variables' writes values built from the inherited process env var RUNNER_TEMP to $GITHUB_ENV without the sanitization step (printf '%s' ... | tr -d '\n\r'). The step reads RUNNER_TEMP but does not set it. A composite action inherits its environment from the calling workflow, so this check treats the value as workflow-controlled. Offending lines: echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}" and echo "RUNNER_TEST_RESULTS_DIR=${RUNNER_TEST_RESULTS_DIR}" >> "${GITHUB_ENV}". Fix: strip newlines from each value right before writing it, e.g. safe=$(printf '%s' "$RUNNER_ARTIFACT_DIR" | tr -d '\n\r').

Locations:

- `action.yml:63`
- `action.yml:67`

### script-injection (severity: high)

Rule (b), unquoted shell variable expansion: step 'Setup useful environment variables' expands the inherited env var RUNNER_TEMP without quotes in RUNNER_ARTIFACT_DIR="$(cygpath ${RUNNER_TEMP})/artifacts". It should be quoted: $(cygpath "${RUNNER_TEMP}").

Locations:

- `action.yml:61`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, script-injection

**Notes:**

Changed `cygpath ${RUNNER_TEMP}` to `cygpath "${RUNNER_TEMP}"` in the 'Setup useful environment variables' step of action.yml. Both values written to GITHUB_ENV (RUNNER_ARTIFACT_DIR and RUNNER_TEST_RESULTS_DIR) are now passed through printf '%s' | tr -d '\n\r' just before they are written. The step works the same as before otherwise. Nothing was run to test the edit. One separate issue I left alone: the step's working-directory points to inputs.repository, which is not declared as an input in action.yml.

