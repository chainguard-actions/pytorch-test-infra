<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261125-022556

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261125-022556** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has composite steps whose uses: refs point at a mutable branch instead of a 40-character commit SHA: 'uses: pytorch/test-infra/.github/actions/setup-uv@main' (line 31) and 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main' (line 115). Pin both to a full commit SHA.

Locations:

- `action.yml:31`
- `action.yml:115`

### github-env-injection (severity: high)

The 'Install dependencies' step writes 'echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV'. RUNNER_TEMP is a process env var this script reads but does not set. A composite action inherits env from the calling workflow, so the check counts this value as workflow-controlled. It is written to $GITHUB_ENV without first being cleaned with printf '%s' ... | tr -d '\n\r'. Clean the value before the write and quote "$GITHUB_ENV".

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

I fixed both findings in action.yml.

1. unpinned-uses: the two sub-actions, setup-uv and get-workflow-job-id, were pointing at the `main` branch. I pinned both to commit 13fc79c71b9a7c86a46d898782991a6418778f0b and kept `# main` as a comment. This is the upstream commit this mirror was built from, so the sub-actions now match the rest of the action. I didn't call lookup_action_sha to check it, because the commit came from the request itself rather than from resolving a tag.

2. github-env-injection: in the 'Install dependencies' step, the venv path is now cleaned with `printf '%s' ... | tr -d '\n\r'` before it is written to $GITHUB_ENV, and "$GITHUB_ENV" is now quoted.

Nothing was run or tested.

