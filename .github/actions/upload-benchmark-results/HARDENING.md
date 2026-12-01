<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261119-192116

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261119-192116** was hardened automatically. 2 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Composite action steps reference actions by a mutable branch instead of a full 40-char commit SHA: 'uses: pytorch/test-infra/.github/actions/setup-uv@main' (line 31) and 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main' (line 115).

Locations:

- `action.yml:31`
- `action.yml:115`

### github-env-injection (severity: high)

Step 'Install dependencies' writes a value built from the inherited process env var RUNNER_TEMP to $GITHUB_ENV without sanitizing it first: 'echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV'. The script reads RUNNER_TEMP but never sets it. In a composite action, the check counts any env var the script does not set itself as controlled by the calling workflow. Fix: set the path with safe=$(printf '%s' "${RUNNER_TEMP}/benchmark-upload-venv" | tr -d '\n\r') and write "VIRTUAL_ENV=$safe" to "$GITHUB_ENV".

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Both findings are fixed in action.yml. Nothing was run to test the changes.

- unpinned-uses: the two sub-actions in the same repo (setup-uv and get-workflow-job-id) were pointing at the `main` branch. They now point at the commit this mirror version was built from, 7f4a746b35c7ac614b8dbfe3eb8a4e25fd23b3a4, with a `# main` comment. That commit comes from the request's upstream_commit, not from looking up `main` (which wasn't done), so the sub-actions now match this release rather than whatever `main` points to today.
- github-env-injection: the venv path built from RUNNER_TEMP now has newlines stripped with `tr -d '\n\r'` before it is written as `VIRTUAL_ENV=$safe` to "$GITHUB_ENV", which is now quoted. The value is unchanged.

### Iteration 2

**Fixes applied:** github-env-injection

**Notes:**

The 'Get device type' step now strips newlines from DEVICE_TYPE with printf '%s' | tr -d '\n\r' before writing it to "$GITHUB_ENV". The variable stays as a bare "$DEVICE_TYPE" reference, so under set -u the step still fails like upstream when DEVICE_TYPE was never set. I also quoted $GITHUB_ENV in the 'Get device name' step, where DEVICE_NAME only ever holds fixed values. Nothing was run to test the change.

