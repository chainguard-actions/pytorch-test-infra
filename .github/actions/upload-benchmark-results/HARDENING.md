<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261109-192709

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261109-192709** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has composite steps whose uses: references point to a branch instead of a full 40-character commit SHA: 'uses: pytorch/test-infra/.github/actions/setup-uv@main' (line 31) and 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main' (line 114).

Locations:

- `action.yml:31`
- `action.yml:114`

### github-env-injection (severity: high)

The 'Install dependencies' step writes 'echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV'. RUNNER_TEMP is an inherited process env var that this run: block reads but does not set, and it is written to $GITHUB_ENV without the required sanitization step (printf '%s' ... | tr -d '\n\r'). The $GITHUB_ENV path is also not quoted.

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

I fixed both findings in action.yml.

- unpinned-uses: The two composite steps no longer point at `@main`. `setup-uv` and `get-workflow-job-id` are now pinned to commit 0569df511711f70601c984fe3a93dac324afc9ce, the upstream commit this mirror version was built from. lookup_action_sha confirmed that commit exists in pytorch/test-infra.
- github-env-injection: The VIRTUAL_ENV value now has newlines and carriage returns stripped (`printf '%s' ... | tr -d '\n\r'`) before it is written, and `$GITHUB_ENV` is now quoted.

I also hardened two writes the findings didn't list. The DEVICE_NAME write now quotes `$GITHUB_ENV`. The DEVICE_TYPE write, which comes from command output, gets the same newline stripping and quoting.

The venv path, device detection and upload logic are unchanged. Nothing was run, so these edits are untested.

