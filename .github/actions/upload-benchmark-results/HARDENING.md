<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261103-202628

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261103-202628** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Composite action steps use mutable branch refs instead of full commit SHAs: 'uses: pytorch/test-infra/.github/actions/setup-uv@main' and 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main'.

Locations:

- `action.yml:31`
- `action.yml:115`

### github-env-injection (severity: high)

The 'Install dependencies' step writes a value built from the inherited process env var RUNNER_TEMP to $GITHUB_ENV without the printf '%s' ... | tr -d '\n\r' sanitization step: 'echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV'. The value is not a literal computed inside the same run block, so the check requires sanitization.

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Both findings are fixed in action.yml.

- **unpinned-uses:** The setup-uv and get-workflow-job-id steps referenced `@main`. Both are now pinned to the full commit `e9b5b0a4c36ebfde49dec880ae77705038009471 # v20261103-202628`. I confirmed with lookup_action_sha that the tag resolves to this commit, which is also the upstream commit for this release.
- **github-env-injection:** The `VIRTUAL_ENV` value is now passed through `printf '%s' ... | tr -d '\n\r'` before it is written to `$GITHUB_ENV`, and `$GITHUB_ENV` is now quoted. The value itself is the same as before.

No tests were run for these changes.

