<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261119-192116

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261119-192116** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml points composite steps at a branch name instead of a commit SHA. The two failing lines are: 'uses: pytorch/test-infra/.github/actions/setup-uv@main' (line 31) and 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main' (line 125). Pin each one to a full 40-character commit SHA.

Locations:

- `action.yml:31`
- `action.yml:125`

### github-env-injection (severity: high)

In the 'Install dependencies' step, line 41 writes the inherited process env var RUNNER_TEMP to $GITHUB_ENV: echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV. The script reads RUNNER_TEMP but never sets it, so check rule (e) treats it as workflow-controlled. Nothing strips newlines first. Strip them with safe=$(printf '%s' "$RUNNER_TEMP" | tr -d '\n\r') and write "VIRTUAL_ENV=${safe}/benchmark-upload-venv" to "$GITHUB_ENV" in double quotes.

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned setup-uv and get-workflow-job-id to pytorch/test-infra commit 7f4a746b35c7ac614b8dbfe3eb8a4e25fd23b3a4 (upstream_commit, the commit this mirror was built from, so the sub-actions match the action's own code), keeping a '# main' comment. In 'Install dependencies', newlines are now stripped from RUNNER_TEMP before writing VIRTUAL_ENV to $GITHUB_ENV, and $GITHUB_ENV is quoted. Nothing was run to test these changes.

