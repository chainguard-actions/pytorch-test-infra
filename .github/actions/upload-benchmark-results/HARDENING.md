<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261125-022556

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261125-022556** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has composite steps that reference actions by branch instead of a full 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/setup-uv@main` (line 31) and `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main` (line 115).

Locations:

- `action.yml:31`
- `action.yml:115`

### github-env-injection (severity: high)

The 'Get device type' step runs `echo "DEVICE_TYPE=$DEVICE_TYPE" >> $GITHUB_ENV` and does not sanitize the value with `printf '%s' ... | tr -d '\n\r'` first. DEVICE_TYPE is not always set inside this script. If the inherited DEVICE_NAME (which the calling workflow can set) matches none of the branches, the script writes a DEVICE_TYPE inherited from the workflow straight to GITHUB_ENV. Even when the script does set it, the value comes from command output (nvidia-smi, rocminfo, lscpu, jq), and newlines are never stripped.

Locations:

- `action.yml:98`

### github-env-injection (severity: high)

The 'Install dependencies' step runs `echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV`. It writes the inherited process env var RUNNER_TEMP, which this run block does not set, to GITHUB_ENV without first sanitizing it with `printf '%s' ... | tr -d '\n\r'`.

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Fixed in action.yml:
- Pinned the two pytorch/test-infra sub-actions (setup-uv and get-workflow-job-id) to the upstream commit 13fc79c71b9a7c86a46d898782991a6418778f0b, with a '# main' comment. I checked that this commit exists. It is the commit this mirror version was built from, so it does not track whatever main points to now.
- The VIRTUAL_ENV and DEVICE_TYPE values now go through printf '%s' | tr -d '\n\r' before they are written to GITHUB_ENV, and $GITHUB_ENV is now quoted.
- Under set -u, a DEVICE_TYPE that is not set still stops the step, the same as upstream.
- I did not change the DEVICE_NAME write in the 'Get device name' step. The script always sets that value itself to a fixed string, and it was not part of the findings.

