<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-windows/v20261210-213405

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-windows/v20261210-213405** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Setup useful environment variables' builds RUNNER_ARTIFACT_DIR and RUNNER_TEST_RESULTS_DIR from the inherited process env var RUNNER_TEMP, which this run: script does not set itself. It then writes them to $GITHUB_ENV without the required `printf '%s' ... | tr -d '\n\r'` sanitization: `echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}"` and `echo "RUNNER_TEST_RESULTS_DIR=${RUNNER_TEST_RESULTS_DIR}" >> "${GITHUB_ENV}"`.

Locations:

- `action.yml:59`
- `action.yml:63`

### script-injection (severity: high)

Rule (b): unquoted shell expansion of an inherited env var in the composite step 'Setup useful environment variables': `RUNNER_ARTIFACT_DIR="$(cygpath ${RUNNER_TEMP})/artifacts"`. Inside the command substitution, ${RUNNER_TEMP} should be double-quoted: `$(cygpath "${RUNNER_TEMP}")`.

Locations:

- `action.yml:57`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, script-injection

**Notes:**

In action.yml, step 'Setup useful environment variables': put double quotes around ${RUNNER_TEMP} inside the cygpath command substitution. Both values are now passed through printf '%s' | tr -d '\n\r' to strip newlines before they are written to $GITHUB_ENV. The assignments are unchanged, so the step still stops if cygpath or mkdir fails, as upstream did. I haven't run the action or any tests after the edit.

