<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-windows/v20261223-191820

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-windows/v20261223-191820** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

The 'Setup useful environment variables' step writes RUNNER_ARTIFACT_DIR and RUNNER_TEST_RESULTS_DIR to $GITHUB_ENV with no sanitization. Both values come from the inherited process env var RUNNER_TEMP, which this run: script reads but does not set itself. Lines: echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}" and echo "RUNNER_TEST_RESULTS_DIR=${RUNNER_TEST_RESULTS_DIR}" >> "${GITHUB_ENV}". Before each write, strip newlines with printf '%s' "$VAR" | tr -d '\n\r'.

Locations:

- `action.yml:63`
- `action.yml:67`

### script-injection (severity: high)

Rule (b) violation: an inherited env var is expanded without quotes in the 'Setup useful environment variables' step: RUNNER_ARTIFACT_DIR="$(cygpath ${RUNNER_TEMP})/artifacts". Quote it inside the command substitution: "$(cygpath "${RUNNER_TEMP}")/artifacts".

Locations:

- `action.yml:61`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, script-injection

**Notes:**

Both fixes are in the 'Setup useful environment variables' step of action.yml. It is untested.

- script-injection: `${RUNNER_TEMP}` inside the `cygpath` command substitution is now quoted. The assignment stays a bare `VAR="$(...)/artifacts"`, so if `cygpath` fails the step still stops, as it did upstream.
- github-env-injection: before each write to $GITHUB_ENV, RUNNER_ARTIFACT_DIR and RUNNER_TEST_RESULTS_DIR are now passed through `printf '%s' | tr -d '\n\r'` to remove newlines. The directories are still created from the original paths.

I changed nothing else.

