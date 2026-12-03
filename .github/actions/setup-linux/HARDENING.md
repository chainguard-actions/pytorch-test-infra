<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-linux/v20261112-155209

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-linux/v20261112-155209** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

A composite action step references a mutable branch ref, not a 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/setup-nvidia@main`. Pin it to a full commit SHA.

Locations:

- `action.yml:86`

### github-env-injection (severity: high)

The 'Setup useful environment variables' step builds RUNNER_ARTIFACT_DIR, RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR from the inherited process env var RUNNER_TEMP. The script reads this variable but does not set it. It then writes the results to $GITHUB_ENV, e.g. `echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}"`, with no `printf '%s' ... | tr -d '\n\r'` sanitization first. Under case (e), env inherited by a composite action counts as workflow-controlled, so a value containing a newline could inject extra environment variables.

Locations:

- `action.yml:65`
- `action.yml:70`
- `action.yml:75`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

I fixed both findings in action.yml. Nothing was run or tested.

1. unpinned-uses: the setup-nvidia step used `pytorch/test-infra/.github/actions/setup-nvidia@main`. It is now pinned to `6f7274a0eff04dd4f8ada574e4e144610cece2c8 # main`. That SHA is the upstream commit given in the request, the test-infra commit this action version was built from. I did not use lookup_action_sha, so it is not the current tip of `main`.

2. github-env-injection: the 'Setup useful environment variables' step now strips newlines and carriage returns from RUNNER_TEMP with `printf '%s' ... | tr -d '\n\r'` before using it to build the three directory paths. Each path is also stripped again before it is written to $GITHUB_ENV. The directories created and the variable names written are the same as before.

