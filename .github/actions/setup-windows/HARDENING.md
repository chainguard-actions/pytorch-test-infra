<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-windows/v20261218-182821

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-windows/v20261218-182821** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Setup useful environment variables' writes values derived from the inherited process env var RUNNER_TEMP (read, not computed, by the composite run script) to $GITHUB_ENV without the sanitization step: `echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}"` and `echo "RUNNER_TEST_RESULTS_DIR=${RUNNER_TEST_RESULTS_DIR}" >> "${GITHUB_ENV}"`. Apply `printf '%s' ... | tr -d '\n\r'` before each write.

Locations:

- `action.yml:59`
- `action.yml:63`

### script-injection (severity: high)

Rule (b): unquoted expansion of the inherited env var RUNNER_TEMP in step 'Setup useful environment variables': `RUNNER_ARTIFACT_DIR="$(cygpath ${RUNNER_TEMP})/artifacts"`. Quote it: `cygpath "${RUNNER_TEMP}"`.

Locations:

- `action.yml:57`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, script-injection

**Notes:**

Both findings are fixed in action.yml, in the 'Setup useful environment variables' step. RUNNER_TEMP is now quoted in the call to cygpath. Before each write to $GITHUB_ENV, the RUNNER_ARTIFACT_DIR and RUNNER_TEST_RESULTS_DIR values now have newlines and carriage returns stripped with printf '%s' ... | tr -d '\n\r'. Nothing else in the step changed, and the cygpath command still runs as a bare assignment, so a failure still stops the step as it did upstream. No tests were run. Not changed: the step's working-directory points at inputs.repository, but the action has no such input, so that expression is empty. This is unchanged from upstream and was not in the findings.

