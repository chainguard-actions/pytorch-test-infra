<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261118-220128

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261118-220128** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Two composite action steps use branch refs instead of full 40-character commit SHAs: line 31 'uses: pytorch/test-infra/.github/actions/setup-uv@main' and line 115 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main'. If that branch changes, the code this action runs changes with it.

Locations:

- `action.yml:31`
- `action.yml:115`

### github-env-injection (severity: high)

The 'Install dependencies' step writes a value built from the inherited process env var RUNNER_TEMP to $GITHUB_ENV without sanitizing it first: 'echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV'. RUNNER_TEMP is not set in this run: block, so under this check it counts as workflow-controlled. Fix: run it through printf '%s' ... | tr -d '\n\r' before the write, and quote "$GITHUB_ENV".

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Both findings are fixed in action.yml. I haven't run the action.

- **unpinned-uses:** The `setup-uv` and `get-workflow-job-id` steps used `@main`. Both now point to bd1d492a2fc0fbc2310fe4ebc4c4250abdbbf25c with a `# main` comment. That is the upstream commit this mirror version was built from, and I checked that it exists in pytorch/test-infra. Because it is a fixed commit, the action no longer picks up later changes to the `main` branch.
- **github-env-injection:** In the 'Install dependencies' step, the `RUNNER_TEMP`-based venv path now goes through `printf '%s' ... | tr -d '\n\r'` before it is written to `$GITHUB_ENV`, and `"$GITHUB_ENV"` is quoted.

I also made two small changes that weren't in the findings. The device-type value, which comes from command output, gets the same newline stripping before its `$GITHUB_ENV` write. And the `DEVICE_NAME` write now quotes `"$GITHUB_ENV"`. Neither changes the values for normal output.

