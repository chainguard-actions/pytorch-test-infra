<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261223-191820

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261223-191820** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml uses composite steps pinned to a mutable branch instead of a 40-char commit SHA: 'uses: pytorch/test-infra/.github/actions/setup-uv@main' (line 31) and 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main' (line 115).

Locations:

- `action.yml:31`
- `action.yml:115`

### github-env-injection (severity: high)

Step 'Install dependencies' writes a value built from the inherited process env var RUNNER_TEMP to $GITHUB_ENV with no sanitization: 'echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV'. The check counts RUNNER_TEMP as workflow-controlled because the script reads it rather than setting it. If the value contained a newline, extra variables could be injected. Fix: strip newlines first with printf '%s' ... | tr -d '\n\r', then write it.

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

I pinned the two pytorch/test-infra sub-actions, setup-uv and get-workflow-job-id, to the upstream commit this mirror version was built from (f2fdb6c091426b150006c620ec46df6d1c252e55), with a '# main' comment. I didn't use lookup_action_sha to check what main points to today; I chose that commit so the sub-actions match the same upstream release. Nothing has been run or tested.

The 'Install dependencies' step now strips newlines from the value built from RUNNER_TEMP before writing VIRTUAL_ENV to $GITHUB_ENV, and quotes "$GITHUB_ENV".

One change beyond the findings: the 'Get device type' step writes DEVICE_TYPE, which comes from command output, to $GITHUB_ENV, so I applied the same newline stripping there. That value only ever holds one line, so the output should be unchanged.

