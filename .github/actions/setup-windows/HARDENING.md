<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-windows/v20261201-180602

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-windows/v20261201-180602** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

The step 'Setup useful environment variables' builds values from the inherited process env var RUNNER_TEMP, which the script reads but does not set. It writes them to $GITHUB_ENV without first running printf '%s' ... | tr -d '\n\r': `echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}"` and `echo "RUNNER_TEST_RESULTS_DIR=${RUNNER_TEST_RESULTS_DIR}" >> "${GITHUB_ENV}"`. Under rule (e), an env var inherited by a composite action counts as workflow-controlled. A newline in the value could inject extra environment variables. Fix: strip newlines from each value with printf '%s' ... | tr -d '\n\r' right before each write.

Locations:

- `action.yml:57`
- `action.yml:61`

### script-injection (severity: high)

Rule (b), unquoted shell expansion of an inherited env var: `RUNNER_ARTIFACT_DIR="$(cygpath ${RUNNER_TEMP})/artifacts"`. ${RUNNER_TEMP} is not quoted inside the command substitution, so the shell splits it on whitespace and expands glob characters. Fix: write it as cygpath "${RUNNER_TEMP}".

Locations:

- `action.yml:55`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, script-injection

**Notes:**

In action.yml, the 'Setup useful environment variables' step now quotes ${RUNNER_TEMP} in the cygpath call. Both values have newlines stripped with printf '%s' | tr -d '\n\r' just before they are written to $GITHUB_ENV. The original assignment that calls cygpath is unchanged, so a cygpath failure still stops the step as it did upstream.

