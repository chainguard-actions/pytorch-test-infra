<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261215-213929

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261215-213929** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Two composite steps in action.yml point at a branch instead of a full 40-character commit SHA. Anyone who can push to that branch can change what this action runs. Lines: 'uses: pytorch/test-infra/.github/actions/setup-uv@main' (line 31) and 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main' (line 115). Fix: pin both to a full commit SHA.

Locations:

- `action.yml:31`
- `action.yml:115`

### github-env-injection (severity: high)

The 'Install dependencies' step runs 'echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV'. RUNNER_TEMP is an inherited process env var that this script does not set itself. Under this check's rules, any inherited env var in a composite action counts as workflow-controlled. The value is written to $GITHUB_ENV without first removing newlines with printf '%s' ... | tr -d '\n\r'. If the value contained a newline, it could add extra variables to the environment. Fix: run safe=$(printf '%s' "${RUNNER_TEMP}/benchmark-upload-venv" | tr -d '\n\r') and write "VIRTUAL_ENV=$safe" to "$GITHUB_ENV".

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned both nested actions (setup-uv and get-workflow-job-id) to pytorch/test-infra@05136ba89b993770acc749c53c849e7312754f91. That is the upstream commit this mirror version was built from, and I confirmed it exists with lookup_action_sha. Each pin keeps a '# main' comment. In 'Install dependencies', the VIRTUAL_ENV value now goes through printf '%s' | tr -d '\n\r' before being written to "$GITHUB_ENV", and $GITHUB_ENV is now quoted. The DEVICE_NAME and DEVICE_TYPE steps still write to $GITHUB_ENV without stripping newlines. They weren't in the findings and I didn't change them: their values come from command output (nvidia-smi, lscpu and similar), not from workflow input.

