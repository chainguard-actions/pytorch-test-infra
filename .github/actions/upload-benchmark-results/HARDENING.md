<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261203-022143

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261203-022143** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has composite steps that point at a mutable branch ref instead of a 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/setup-uv@main` and `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`.

Locations:

- `action.yml:31`
- `action.yml:115`

### github-env-injection (severity: high)

The 'Install dependencies' step writes `echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV`. RUNNER_TEMP is an inherited process env var that this script reads but does not set, and the value is written to GITHUB_ENV without first being cleaned with `printf '%s' ... | tr -d '\n\r'`.

Locations:

- `action.yml:41`

### github-env-injection (severity: high)

The 'Get device type' step writes `echo "DEVICE_TYPE=$DEVICE_TYPE" >> $GITHUB_ENV` without the `printf '%s' ... | tr -d '\n\r'` cleanup. If DEVICE_NAME (an inherited env var) matches none of the branches, DEVICE_TYPE is never assigned, so the step forwards whatever DEVICE_TYPE value it inherited from the calling environment. Command output, which may contain newlines, is also written as-is.

Locations:

- `action.yml:98`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

I pinned both pytorch/test-infra sub-action uses (setup-uv and get-workflow-job-id) to aa0bad8d660e413f600e31dcd8d9db676e3e56cc, the upstream commit this version was built from, with a '# main' comment. I didn't look up the SHA: it is the upstream_commit from the request, so the sub-actions now run at the same commit as this action rather than at whatever main currently points to. The values written to GITHUB_ENV for VIRTUAL_ENV, DEVICE_TYPE and DEVICE_NAME now go through printf '%s' | tr -d '\n\r' first, and the $GITHUB_ENV target is quoted. DEVICE_NAME wasn't flagged; I changed it so all three writes match. Nothing was run or tested. Separately, the action calls three Python scripts under ../../scripts that aren't in this directory. That is upstream's layout, and the scripts need to be present when the action is published.

