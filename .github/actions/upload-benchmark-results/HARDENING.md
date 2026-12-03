<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261119-192116

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261119-192116** was hardened automatically. 1 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Two composite steps in action.yml point at a branch instead of a full 40-character commit SHA: 'uses: pytorch/test-infra/.github/actions/setup-uv@main' (line 31) and 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main' (line 115). Whatever is pushed to that branch next will run in this action. Pin both to a commit SHA.

Locations:

- `action.yml:31`
- `action.yml:115`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses

**Notes:**

Pinned both sub-action references in action.yml (setup-uv and get-workflow-job-id) from @main to pytorch/test-infra commit 7f4a746b35c7ac614b8dbfe3eb8a4e25fd23b3a4 (upstream commit for v20261119-192116, verified via lookup_action_sha), with a '# v20261119-192116' comment.

### Iteration 2

**Fixes applied:** github-env-injection

**Notes:**

In action.yml I fixed the flagged 'Install dependencies' step. RUNNER_TEMP now has newlines stripped (printf '%s' "$RUNNER_TEMP" | tr -d '\n\r') before VIRTUAL_ENV is written to "$GITHUB_ENV", and $GITHUB_ENV is now quoted. The exported VIRTUAL_ENV and the uv commands are unchanged. I also changed something that wasn't in the findings: the 'Get device type' step writes DEVICE_TYPE, which comes from command output, to $GITHUB_ENV, so it now gets the same newline stripping when it's written. Nothing was run to test either change.

