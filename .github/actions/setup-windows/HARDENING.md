<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-windows/v20261201-041850

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-windows/v20261201-041850** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): an inherited env var is expanded without quotes in the composite step 'Setup useful environment variables': `RUNNER_ARTIFACT_DIR="$(cygpath ${RUNNER_TEMP})/artifacts"`. ${RUNNER_TEMP} is not quoted inside the command substitution, so the shell splits it on whitespace and expands globs. Fix: `$(cygpath "${RUNNER_TEMP}")`.

Locations:

- `action.yml:63`

### github-env-injection (severity: high)

The step 'Setup useful environment variables' writes RUNNER_ARTIFACT_DIR and RUNNER_TEST_RESULTS_DIR to $GITHUB_ENV. Both are built from the inherited process env var RUNNER_TEMP, which this run block does not set. Neither value goes through `printf '%s' ... | tr -d '\n\r'` before the write (`echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}"` and `echo "RUNNER_TEST_RESULTS_DIR=${RUNNER_TEST_RESULTS_DIR}" >> "${GITHUB_ENV}"`).

Locations:

- `action.yml:65`
- `action.yml:69`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection, github-env-injection

**Notes:**

Both findings are fixed in the 'Setup useful environment variables' step of action.yml. Nothing was run to test the changes.

- script-injection: `${RUNNER_TEMP}` is now in quotes when passed to `cygpath`, so a path with spaces or wildcard characters stays one argument. The `cygpath` result goes into its own variable first. That way, if `cygpath` fails, the step still stops on that line.
- github-env-injection: `RUNNER_ARTIFACT_DIR` and `RUNNER_TEST_RESULTS_DIR` now have newlines and carriage returns stripped (`printf '%s' ... | tr -d '\n\r'`) before being written to `$GITHUB_ENV`.

Nothing else in the step changed: the directories it creates and the variable names it sets are the same as before.

