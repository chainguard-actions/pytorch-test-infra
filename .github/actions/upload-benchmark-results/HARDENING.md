<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261118-220128

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261118-220128** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml references composite steps by a mutable branch ref instead of a 40-character commit SHA: 'uses: pytorch/test-infra/.github/actions/setup-uv@main' and 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main'.

Locations:

- `action.yml:31`
- `action.yml:118`

### github-env-injection (severity: high)

The 'Install dependencies' step writes a value built from the inherited process env var RUNNER_TEMP to $GITHUB_ENV ('echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV'). It does not run the value through printf '%s' ... | tr -d '\n\r' first. This composite action does not set that variable itself, so the check treats it as workflow-controlled.

Locations:

- `action.yml:40`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

I pinned the two sub-actions from the same repo, pytorch/test-infra (setup-uv and get-workflow-job-id), to bd1d492a2fc0fbc2310fe4ebc4c4250abdbbf25c. That is the upstream commit this version was built from, not today's main, so the sub-actions stay in step with the rest of the action; the '# main' comment is kept. I took this SHA from the request and did not run lookup_action_sha. In the 'Install dependencies' step, the VIRTUAL_ENV value built from RUNNER_TEMP now has newlines stripped with printf '%s' ... | tr -d '\n\r' before it is written to "$GITHUB_ENV" (now quoted). Nothing was run to test these edits. Not flagged and left unchanged: the device-detection steps also write DEVICE_NAME and DEVICE_TYPE to $GITHUB_ENV without stripping newlines, and DEVICE_TYPE comes from command output.

