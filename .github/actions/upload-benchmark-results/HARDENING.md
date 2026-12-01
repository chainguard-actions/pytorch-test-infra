<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261125-022556

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261125-022556** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Two composite steps in action.yml point at a branch instead of a full 40-character commit SHA. Whoever controls the upstream `main` branch can change the code this action runs. Failing references: `uses: pytorch/test-infra/.github/actions/setup-uv@main` (line 31) and `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main` (line 115).

Locations:

- `action.yml:31`
- `action.yml:115`

### github-env-injection (severity: high)

The 'Install dependencies' step writes `echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV`. RUNNER_TEMP is an inherited process env var: this script reads it but never sets it. It goes into $GITHUB_ENV without the required `printf '%s' ... | tr -d '\n\r'` step first. RUNNER_TEMP is normally set by the runner, but the check treats any inherited variable in a composite action as workflow-controlled, so this write fails.

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

I fixed both findings in action.yml. The analysis pass hasn't been run again to confirm they're cleared.

1. unpinned-uses: The two sub-actions in the same repo, setup-uv and get-workflow-job-id, used to point at the `main` branch. They now point at the full commit SHA 13fc79c71b9a7c86a46d898782991a6418778f0b, with a `# main` comment. I took that SHA from the request's upstream_commit, the pytorch/test-infra commit this version was built from, rather than looking up where `main` points now. So the sub-actions now match the version of the action being published instead of tracking current main.

2. github-env-injection: In the 'Install dependencies' step, the venv path built from RUNNER_TEMP is now passed through `printf '%s' ... | tr -d '\n\r'` before it is written to $GITHUB_ENV, and $GITHUB_ENV is now quoted. The step behaves the same as before.

