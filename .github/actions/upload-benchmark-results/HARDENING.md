<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261211-003156

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261211-003156** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml uses actions by a mutable branch ref, not a 40-character commit SHA: line 31 `uses: pytorch/test-infra/.github/actions/setup-uv@main` and line 115 `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`. Whoever controls the main branch of pytorch/test-infra can change the code these steps run. Pin each one to a full commit SHA.

Locations:

- `action.yml:31`
- `action.yml:115`

### github-env-injection (severity: high)

The 'Install dependencies' step writes a value built from an inherited process env var to $GITHUB_ENV without cleaning it first: `echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV`. The script never sets RUNNER_TEMP itself, so the check treats it as inherited from the environment, and it has no `printf '%s' ... | tr -d '\n\r'` step before the write. Fix: `safe=$(printf '%s' "${RUNNER_TEMP}/benchmark-upload-venv" | tr -d '\n\r'); echo "VIRTUAL_ENV=$safe" >> "$GITHUB_ENV"`.

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

I pinned both pytorch/test-infra sub-actions (setup-uv and get-workflow-job-id) to 713d1fc226cdde70c2a4bfaf3e30d6e465acd240. That is the commit this mirror version was built from, and lookup_action_sha confirms the tag v20261211-003156 points to it. Each pin keeps the tag as a trailing comment. In the 'Install dependencies' step, VIRTUAL_ENV now has newline and carriage-return characters stripped before it is written to $GITHUB_ENV, and $GITHUB_ENV is quoted. I also applied the same stripping to the DEVICE_TYPE write in the 'Get device type' step. That one was not flagged, but its value comes from command output. Its behaviour under set -u is unchanged: it still stops the step if DEVICE_TYPE is unset, as before. Nothing has been run or re-analyzed since these edits.

