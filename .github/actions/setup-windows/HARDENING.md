<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-windows/v20261215-213929

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-windows/v20261215-213929** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Setup useful environment variables' writes values derived from the inherited process env var RUNNER_TEMP to $GITHUB_ENV without sanitising them first: `echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}"` and `echo "RUNNER_TEST_RESULTS_DIR=${RUNNER_TEST_RESULTS_DIR}" >> "${GITHUB_ENV}"`. A composite action inherits its env from the calling workflow, so the check treats this var as untrusted. Fix: run each value through `printf '%s' ... | tr -d '\n\r'` right before the write. (The runner normally sets RUNNER_TEMP, and GitHub says RUNNER_* defaults can't be overridden, so the real risk is low. It still fails this check as written.)

Locations:

- `action.yml:60`
- `action.yml:64`

### script-injection (severity: high)

Rule (b), unquoted env var expansion in step 'Setup useful environment variables': `RUNNER_ARTIFACT_DIR="$(cygpath ${RUNNER_TEMP})/artifacts"`. ${RUNNER_TEMP} is not quoted inside the command substitution. Fix: change it to `cygpath "${RUNNER_TEMP}"`.

Locations:

- `action.yml:58`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, script-injection

**Notes:**

In action.yml, step 'Setup useful environment variables': ${RUNNER_TEMP} inside the cygpath command substitution is now in double quotes. Before each value is written to $GITHUB_ENV, it is passed through printf '%s' | tr -d '\n\r'. Nothing else changed. If cygpath fails, the step still stops, as before: the plain variable assignment carries the exit status of the command substitution.

