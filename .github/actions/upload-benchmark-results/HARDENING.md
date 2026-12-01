<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261201-041850

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261201-041850** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has composite steps that reference actions by the mutable branch `@main` instead of a full 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/setup-uv@main` (line 31) and `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main` (line 115).

Locations:

- `action.yml:31`
- `action.yml:115`

### github-env-injection (severity: high)

The 'Install dependencies' step runs `echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV`. RUNNER_TEMP is a process env var this run: script reads but does not set, so in a composite action it comes from the calling environment and counts as workflow-controlled under this check. It is written to $GITHUB_ENV without first passing through `printf '%s' ... | tr -d '\n\r'`, and $GITHUB_ENV is also unquoted.

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned both pytorch/test-infra sub-actions (setup-uv and get-workflow-job-id) to 004c2a883da8ee8b9e24801b85ecb817440c5c70 instead of @main. I checked with lookup_action_sha that this commit exists; it is the upstream commit this mirror version was built from. In the Install dependencies step, the VIRTUAL_ENV value now passes through printf | tr -d '\n\r' before it is written to $GITHUB_ENV, and $GITHUB_ENV is now quoted. Nothing was run to test these changes.

