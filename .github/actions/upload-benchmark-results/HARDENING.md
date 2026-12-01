<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261125-223308

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261125-223308** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has composite steps whose uses: refs point at a mutable branch instead of a 40-character commit SHA: 'uses: pytorch/test-infra/.github/actions/setup-uv@main' and 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main'.

Locations:

- `action.yml:31`
- `action.yml:116`

### github-env-injection (severity: high)

The 'Install dependencies' step writes 'echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV'. RUNNER_TEMP is a process env var that this composite action inherits. The script reads it but never sets it, so the check counts it as workflow-controlled. The step writes it to $GITHUB_ENV without first running printf '%s' ... | tr -d '\n\r'. Fix: compute the path into a variable, strip newlines with tr -d '\n\r', then write it to "$GITHUB_ENV".

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Both sub-action references in action.yml were on the moving `main` branch. I pinned them to commit d50cbade0e174f113111122f50b7a814b9b4c61d and kept a `# main` comment for readability. That commit is the upstream_commit from the request: it's what this mirror version was built from, so the sub-actions match the rest of the action. I didn't confirm it with lookup_action_sha; looking up `main` returned a newer commit, 4fb10c1. In the 'Install dependencies' step, the VIRTUAL_ENV path is now built in a variable first, with newlines stripped (`printf '%s' ... | tr -d '\n\r'`), and then written to "$GITHUB_ENV" (now quoted). Nothing was run or tested after the edits.

