<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-linux/v20261208-194157

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-linux/v20261208-194157** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

A composite action step points to a branch, not a full 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/setup-nvidia@main`. Anyone who can push to that branch changes the code this action runs.

Locations:

- `action.yml:91`

### github-env-injection (severity: high)

The 'Setup useful environment variables' step writes values built from the inherited process env var RUNNER_TEMP to $GITHUB_ENV without the `printf '%s' ... | tr -d '\n\r'` sanitization step first. The script reads RUNNER_TEMP but does not set it, so under this check it counts as workflow-controlled. Examples: `echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}"` (also RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR), where each value is "${RUNNER_TEMP}/...".

Locations:

- `action.yml:66`
- `action.yml:71`
- `action.yml:76`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

I fixed both findings in action.yml; nothing has been run to test the changes.

1. **unpinned-uses:** The nested `pytorch/test-infra/.github/actions/setup-nvidia@main` step now points to the full commit 70bf554f944e7dd59dcf2045c088a16dbc1c3fca, with a comment naming the version. That is the commit this mirror version was built from, so setup-nvidia now comes from that same snapshot of the repo instead of whatever `main` holds today. The trade-off is that it won't pick up later changes pushed to `main`. I used this commit directly rather than looking up where `main` currently points.

2. **github-env-injection:** In the 'Setup useful environment variables' step, each of RUNNER_ARTIFACT_DIR, RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR is now passed through `printf '%s' | tr -d '\n\r'` before being written to $GITHUB_ENV. The `rm -rf` and `mkdir` on those directories still use the original paths, as before. These paths come from RUNNER_TEMP, which never contains newlines, so the written values stay exactly the same.

