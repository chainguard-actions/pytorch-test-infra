<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261118-220128

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261118-220128** was hardened automatically. 1 finding(s) were identified and resolved across 3 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml refers to composite action steps by a branch name instead of a full 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/setup-uv@main` (line 31) and `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main` (line 114). Pin each one to a commit SHA.

Locations:

- `action.yml:31`
- `action.yml:114`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses

**Notes:**

Pinned both composite steps in action.yml from @main to commit bd1d492a2fc0fbc2310fe4ebc4c4250abdbbf25c, with a trailing '# main (v20261118-220128)' comment so the original ref is still readable. Those steps are pytorch/test-infra/.github/actions/setup-uv (line 31) and get-workflow-job-id (line 114). That SHA is upstream_commit, the pytorch/test-infra commit this action version was built from, so the two sub-actions now match the action's own code instead of following main. I confirmed the SHA resolves in pytorch/test-infra with lookup_action_sha. Nothing else changed and nothing was run.

### Iteration 2

**Fixes applied:** github-env-injection

**Notes:**

In the 'Install dependencies' step of action.yml, the VIRTUAL_ENV path built from RUNNER_TEMP now has newline and carriage-return characters stripped before it is written to $GITHUB_ENV. $GITHUB_ENV is also quoted now. RUNNER_TEMP never contains those characters in normal use, so the action should behave exactly as before. I haven't run it.

### Iteration 3

**Fixes applied:** github-env-injection

**Notes:**

In action.yml, the 'Get device type' step used to write DEVICE_TYPE to $GITHUB_ENV unfiltered. It now first strips newlines and carriage returns with printf '%s' "$DEVICE_TYPE" | tr -d '\n\r', then writes the result to the quoted "$GITHUB_ENV". I made the same change to the DEVICE_NAME write in 'Get device name'. That one wasn't flagged and its value only comes from fixed strings in the script, but sanitizing it costs nothing. The scripts still run under set -eux and the device-detection logic is untouched. I didn't run the action to test this.

