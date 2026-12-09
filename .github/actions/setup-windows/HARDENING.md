<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-windows/v20261208-194157

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-windows/v20261208-194157** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Setup useful environment variables' builds values from the inherited process env var RUNNER_TEMP. This composite action does not set RUNNER_TEMP itself, so the check treats it as workflow-controlled. The values are written to $GITHUB_ENV without the required sanitization step (printf '%s' ... | tr -d '\n\r'): `echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}"` and `echo "RUNNER_TEST_RESULTS_DIR=${RUNNER_TEST_RESULTS_DIR}" >> "${GITHUB_ENV}"`. If the value contains a newline, extra environment variables can be injected.

Locations:

- `action.yml:59`
- `action.yml:63`

### script-injection (severity: high)

Rule (b): unquoted shell expansion of an inherited env var in a composite action run block. The line is `RUNNER_ARTIFACT_DIR="$(cygpath ${RUNNER_TEMP})/artifacts"`. ${RUNNER_TEMP} inside the command substitution is not double-quoted, so the value can be word-split and glob-expanded. Fix: write it as "$(cygpath "${RUNNER_TEMP}")/artifacts".

Locations:

- `action.yml:57`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, script-injection

**Notes:**

In the 'Setup useful environment variables' step of action.yml, I put double quotes around ${RUNNER_TEMP} in the cygpath call. RUNNER_ARTIFACT_DIR and RUNNER_TEST_RESULTS_DIR now have newlines and carriage returns removed (printf '%s' | tr -d '\n\r') before they are written to $GITHUB_ENV. No other behavior changed. I did not run anything to test the edit. Separately, the step's working-directory refers to inputs.repository, which the action never declares. Upstream has it that way too, so I left it alone.

