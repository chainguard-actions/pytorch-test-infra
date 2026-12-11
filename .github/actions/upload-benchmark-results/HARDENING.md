<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261210-213405

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261210-213405** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has composite steps that reference actions by branch name instead of a full 40-character commit SHA: 'uses: pytorch/test-infra/.github/actions/setup-uv@main' and 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main'.

Locations:

- `action.yml:31`
- `action.yml:115`

### github-env-injection (severity: high)

The 'Install dependencies' step writes the inherited process env var RUNNER_TEMP to $GITHUB_ENV without sanitising it first: 'echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV'. This run script reads RUNNER_TEMP but never sets it, so the check counts it as workflow-controlled. It needs to go through printf '%s' ... | tr -d '\n\r' before the write, and $GITHUB_ENV should be quoted.

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned both sub-actions, setup-uv and get-workflow-job-id, to pytorch/test-infra@7e9b3b1a1dbe5dea2a0955ee6ff3e4d0e6f5ab85 with a '# main' comment. I got that SHA by looking up the current main branch. It is not the upstream_commit fe0447cf, so the sub-actions are not necessarily the versions this release was built with. The 'Install dependencies' step now runs the VIRTUAL_ENV value through printf '%s' | tr -d '\n\r' before writing it, and $GITHUB_ENV is quoted. Nothing was tested.

