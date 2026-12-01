<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261125-223308

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261125-223308** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has composite steps that reference actions by a branch name, not a full 40-character commit SHA: 'uses: pytorch/test-infra/.github/actions/setup-uv@main' (line 31) and 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main' (line 117). Anyone who can push to that branch controls the code these steps run.

Locations:

- `action.yml:31`
- `action.yml:117`

### github-env-injection (severity: high)

The 'Install dependencies' step writes 'echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV'. RUNNER_TEMP is an environment variable this composite action inherits; the script does not compute it. It goes into $GITHUB_ENV without the required `printf '%s' ... | tr -d '\n\r'` step, so a newline in the value could inject extra environment variables. Fix: strip CR and LF first (e.g. `safe=$(printf '%s' "${RUNNER_TEMP}/benchmark-upload-venv" | tr -d '\n\r')`), then write `echo "VIRTUAL_ENV=$safe" >> "$GITHUB_ENV"`.

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned the setup-uv and get-workflow-job-id sub-actions to commit d50cbade0e174f113111122f50b7a814b9b4c61d, the upstream commit this version was built from. Both keep a '# main' comment. The VIRTUAL_ENV write to $GITHUB_ENV now strips CR/LF first and quotes "$GITHUB_ENV". I also applied the same newline stripping to the DEVICE_TYPE write, which takes its value from command output.

