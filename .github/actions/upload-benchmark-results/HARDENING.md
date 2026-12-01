<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261130-235633

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261130-235633** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml references composite steps by a mutable branch instead of a 40-character commit SHA: 'uses: pytorch/test-infra/.github/actions/setup-uv@main' and 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main'. Whoever controls those branches can change the code this action runs. Pin both to a full commit SHA.

Locations:

- `action.yml:31`
- `action.yml:117`

### github-env-injection (severity: high)

The 'Install dependencies' step writes 'echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV'. RUNNER_TEMP is a process env var this script reads but does not set, so in a composite action the calling workflow controls it. The value goes into $GITHUB_ENV without the printf '%s' ... | tr -d '\n\r' sanitization, so a value containing a newline could inject extra environment variables. Strip newlines from the value before the write, and quote "$GITHUB_ENV".

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

In action.yml, both pytorch/test-infra sub-actions (setup-uv and get-workflow-job-id) were pinned from @main to bd5e508b2d5c4c38dceab9355b05946193abc108 # v20261130-235633. That is the upstream commit this mirror was built from, and lookup_action_sha confirmed it exists. In the 'Install dependencies' step, the VIRTUAL_ENV value now has newlines stripped (printf '%s' ... | tr -d '\n\r') before it is written to $GITHUB_ENV, and "$GITHUB_ENV" is now quoted. Two other $GITHUB_ENV writes (DEVICE_NAME and DEVICE_TYPE) were not in the findings and were left unchanged.

