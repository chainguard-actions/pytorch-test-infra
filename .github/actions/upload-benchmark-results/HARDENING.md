<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261109-192709

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261109-192709** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has composite steps whose uses: refs point to a mutable branch, not a 40-character commit SHA: 'uses: pytorch/test-infra/.github/actions/setup-uv@main' (line 31) and 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main' (line 125). Pin both to a full commit SHA.

Locations:

- `action.yml:31`
- `action.yml:125`

### github-env-injection (severity: high)

The 'Install dependencies' step writes 'echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV'. RUNNER_TEMP is a process env var the step inherits; this run: script does not set it. Under the check's composite-action rule that makes it workflow-controlled, and it is written to $GITHUB_ENV without the printf '%s' ... | tr -d '\n\r' sanitization. Strip newlines first (e.g. safe=$(printf '%s' "${RUNNER_TEMP}/benchmark-upload-venv" | tr -d '\n\r')), then write it to "$GITHUB_ENV".

Locations:

- `action.yml:40`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

I pinned both pytorch/test-infra sub-action uses: refs (setup-uv and get-workflow-job-id) to 0569df511711f70601c984fe3a93dac324afc9ce, with a '# main' comment. That is the upstream_commit this mirror was built from, so the sub-actions match the action's own code. Current main resolves to 415810dbc9fba1846c86594464a1afc36f361618, but I didn't use it because it is newer than the build commit. In the 'Install dependencies' step, the VIRTUAL_ENV value now has newlines stripped with printf '%s' ... | tr -d '\n\r' before it is written to the quoted "$GITHUB_ENV". The value is unchanged. Nothing was run to test these edits.

