<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-linux/v20261218-031306

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-linux/v20261218-031306** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

A composite step references an action by a mutable branch instead of a full commit SHA: `uses: pytorch/test-infra/.github/actions/setup-nvidia@main`. Whoever controls that branch can change the code this action runs. Pin it to a 40-character commit SHA.

Locations:

- `action.yml:95`

### github-env-injection (severity: high)

The 'Setup useful environment variables' step writes values built from the inherited process env var RUNNER_TEMP to $GITHUB_ENV with no newline stripping. RUNNER_TEMP is read from the environment, not set in the script. Affected lines: `echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}"` and the same pattern for RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR. The check treats an inherited env var like this as workflow-controlled. Pass each value through `printf '%s' ... | tr -d '\n\r'` before writing it.

Locations:

- `action.yml:68`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned the setup-nvidia sub-action to f069e0f4371ec93daa120bdf98fdfc22ace12317. I took that SHA from the request's upstream_commit, which is the pytorch/test-infra commit this version was built from. I did not resolve it with lookup_action_sha, because `main` has moved on since this release. In the 'Setup useful environment variables' step, the RUNNER_ARTIFACT_DIR, RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR values now have newlines stripped with `printf '%s' ... | tr -d '\n\r'` before they are written to GITHUB_ENV. Nothing was tested; the action was not run after these edits.

