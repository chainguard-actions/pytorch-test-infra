<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-linux/v20261119-192116

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-linux/v20261119-192116** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

A composite action step points to a branch, not a full 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/setup-nvidia@main`. Whoever controls that branch can change the code this action runs.

Locations:

- `action.yml:86`

### github-env-injection (severity: high)

The 'Setup useful environment variables' step writes values built from the inherited process env var RUNNER_TEMP to $GITHUB_ENV without first running `printf '%s' ... | tr -d '\n\r'`. The writes are `echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}"`, plus the same pattern for RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR. Each value is `"${RUNNER_TEMP}/..."`. RUNNER_TEMP is not set inside this script, so under rule (e) it counts as workflow-controlled. The runner normally sets RUNNER_TEMP, so this is unlikely to be exploitable in practice, but the check flags it.

Locations:

- `action.yml:68`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned the setup-nvidia step to a full commit SHA, 7f4a746b35c7ac614b8dbfe3eb8a4e25fd23b3a4, with a '# main' comment. This is the upstream_commit this action version was built from, in the same test-infra repo. It is not the current tip of main, and I did not check it against main with lookup_action_sha. In the 'Setup useful environment variables' step, newlines are now stripped from RUNNER_TEMP and from each directory value before it is written to $GITHUB_ENV, using printf '%s' | tr -d '\n\r'. When RUNNER_TEMP has no newlines, which is normal, the step behaves exactly as before. I have not run the action after these edits.

