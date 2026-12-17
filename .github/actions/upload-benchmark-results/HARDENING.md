<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261217-001248

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261217-001248** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has composite steps that point to a branch instead of a full 40-character commit SHA: 'uses: pytorch/test-infra/.github/actions/setup-uv@main' (line 31) and 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main' (line 115).

Locations:

- `action.yml:31`
- `action.yml:115`

### github-env-injection (severity: high)

The 'Install dependencies' step writes 'echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV' to $GITHUB_ENV. RUNNER_TEMP comes from the inherited process environment and is not set by this run: script, and it is not passed through the sanitization step printf '%s' ... | tr -d '\n\r' before the write. Under the check's rule for composite actions, inherited env vars count as caller-controlled. RUNNER_TEMP is normally set by the runner itself, so the real risk is lower than for a value a caller sets directly.

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

I pinned both pytorch/test-infra sub-action references (setup-uv and get-workflow-job-id) from @main to the upstream commit 0d7f1347ad1d1cdf05dd569b8df193ec051778f7, with a '# main' comment. The request gives this as both upstream_ref and upstream_commit, so the sub-actions now run from the same commit as the action itself. I didn't call lookup_action_sha to confirm it. In the 'Install dependencies' step, the VIRTUAL_ENV value now has newlines stripped with printf | tr -d '\n\r' before it is written, and $GITHUB_ENV is quoted. The export and the venv path are unchanged. Not changed: the 'Get device name' and 'Get device type' steps also write DEVICE_NAME and DEVICE_TYPE to $GITHUB_ENV without stripping newlines. DEVICE_TYPE comes from tool output such as nvidia-smi and lscpu. Neither write was in the findings, so I left both as upstream had them. Nothing has been run or tested.

