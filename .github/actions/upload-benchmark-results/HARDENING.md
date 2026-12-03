<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261125-022556

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261125-022556** was hardened automatically. 1 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has composite steps that reference actions by a mutable branch instead of a full 40-character commit SHA: line 31 `uses: pytorch/test-infra/.github/actions/setup-uv@main` and line 115 `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`. Pin each one to a commit SHA, with the branch or tag name in a trailing comment.

Locations:

- `action.yml:31`
- `action.yml:115`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses

**Notes:**

In action.yml, I pinned the two steps that pointed at the mutable `main` branch: `pytorch/test-infra/.github/actions/setup-uv` and `.../get-workflow-job-id`. Both now use commit 13fc79c71b9a7c86a46d898782991a6418778f0b with a trailing `# main` comment. I didn't look up the SHA. It is the upstream_commit from the request, which comes from the same pytorch/test-infra repo, so these two helper actions now run at the exact commit this release was built from. Today's tip of `main` would be a different commit. I didn't run the action to test the change.

### Iteration 2

**Fixes applied:** github-env-injection

**Notes:**

Fixed the 'Install dependencies' step in action.yml. The VIRTUAL_ENV value built from RUNNER_TEMP now goes through printf '%s' | tr -d '\n\r' before it is written to $GITHUB_ENV, and $GITHUB_ENV is now quoted. While there I made two extra changes the finding didn't ask for. The DEVICE_TYPE value comes from command output (nvidia-smi, lscpu and similar), so it gets the same newline stripping before it is written to $GITHUB_ENV. I also quoted $GITHUB_ENV on the DEVICE_NAME and DEVICE_TYPE writes. No other behaviour changed, and nothing has been run to test these edits.

