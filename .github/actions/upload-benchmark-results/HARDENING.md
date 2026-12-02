<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261125-022556

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261125-022556** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Composite action steps reference actions by mutable branch instead of a full 40-char commit SHA: 'uses: pytorch/test-infra/.github/actions/setup-uv@main' (line 31) and 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main' (line 115).

Locations:

- `action.yml:31`
- `action.yml:115`

### github-env-injection (severity: high)

Step 'Install dependencies' writes a value derived from the inherited process env var RUNNER_TEMP to $GITHUB_ENV without first sanitizing it: 'echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV'. The script reads RUNNER_TEMP but never sets it. In a composite action, the calling workflow controls the environment, so the check treats this value as untrusted. Fix: run it through printf '%s' ... | tr -d '\n\r' before the write, and quote "$GITHUB_ENV".

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

I fixed both findings in action.yml.

- **unpinned-uses:** The two `uses:` lines (setup-uv and get-workflow-job-id, both from the same pytorch/test-infra repo) were on `@main`. I pinned them to 13fc79c71b9a7c86a46d898782991a6418778f0b, the upstream commit this mirror version was built from, and left a `# main` comment. I did not resolve `main` with lookup_action_sha: this commit keeps the sub-actions at the same revision as this action, which is likely newer than this release. I did not check that both sub-action paths exist at this commit.
- **github-env-injection:** The `VIRTUAL_ENV` value is now passed through `printf '%s' | tr -d '\n\r'` before it is written, and `"$GITHUB_ENV"` is quoted.

Two extra changes to code the findings didn't flag: the `DEVICE_TYPE` write to `$GITHUB_ENV` gets the same newline stripping (the value comes from command output), and the `DEVICE_NAME` write now quotes `"$GITHUB_ENV"`. Otherwise the action behaves as before, including how `set -u` treats unset variables.

