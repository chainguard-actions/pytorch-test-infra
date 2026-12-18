<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261218-031306

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261218-031306** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Composite action steps use mutable branch refs rather than 40-character commit SHAs: line 31 'uses: pytorch/test-infra/.github/actions/setup-uv@main' and line 115 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main'.

Locations:

- `action.yml:31`
- `action.yml:115`

### github-env-injection (severity: high)

The 'Install dependencies' step writes a value built from the inherited process env var RUNNER_TEMP to $GITHUB_ENV without sanitising it first: 'echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV'. RUNNER_TEMP is not set inside this run: script, so under this check it counts as workflow-controlled. Strip newlines first (safe=$(printf '%s' "$RUNNER_TEMP/benchmark-upload-venv" | tr -d '\n\r')), then write "VIRTUAL_ENV=$safe" to "$GITHUB_ENV".

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

I pinned both pytorch/test-infra sub-action references (setup-uv and get-workflow-job-id) to f069e0f4371ec93daa120bdf98fdfc22ace12317. That is the upstream commit this version was built from, taken from the request; I did not look it up separately. The VIRTUAL_ENV value now has newlines stripped before it is written to "$GITHUB_ENV", and that variable is now quoted. The DEVICE_TYPE value written to GITHUB_ENV, which comes from command output and wasn't part of the findings, also has newlines stripped. Nothing was run to test these changes.

