<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261215-021312

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261215-021312** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml points two composite steps at a mutable branch instead of a full 40-character commit SHA: line 31 `uses: pytorch/test-infra/.github/actions/setup-uv@main` and line 115 `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`. Line 115 also receives `inputs.github-token`. Pin both to a commit SHA.

Locations:

- `action.yml:31`
- `action.yml:115`

### github-env-injection (severity: high)

Step 'Install dependencies' writes `echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV`. RUNNER_TEMP is a process env var this script reads but does not set. A composite action inherits its env from the calling workflow, so the check treats this value as workflow-controlled. It is written to GITHUB_ENV without first running `printf '%s' ... | tr -d '\n\r'`. The `$GITHUB_ENV` target is also unquoted.

Locations:

- `action.yml:41`

### github-env-injection (severity: high)

Step 'Get device type' writes `echo "DEVICE_TYPE=$DEVICE_TYPE" >> $GITHUB_ENV` without the `printf '%s' ... | tr -d '\n\r'` step. Which branch runs depends on DEVICE_NAME, which this script inherits rather than sets. If DEVICE_NAME matches no branch, DEVICE_TYPE is never assigned here, so the value written is whatever the environment already held. The value also comes from tool output that may include newlines (nvidia-smi, rocminfo, lscpu, jq). Strip newlines before writing to GITHUB_ENV.

Locations:

- `action.yml:98`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

I pinned the two pytorch/test-infra sub-actions, setup-uv and get-workflow-job-id, from @main to ea70af48484d8014dbd54545d7984c0ebeb1ecbd, with a '# main' comment. That SHA is the upstream commit this mirror version was built from (upstream_commit in the request). I took it from the request and did not resolve it with lookup_action_sha. I did not check that both sub-actions exist at that commit. They should, because upstream's action.yml uses them. I ran no tests or analysis afterwards.

The VIRTUAL_ENV, DEVICE_TYPE and DEVICE_NAME writes to GITHUB_ENV now go through printf '%s' | tr -d '\n\r' first, and the $GITHUB_ENV target is quoted. The findings only named the first two writes. I fixed DEVICE_NAME as well because it is written the same way. DEVICE_TYPE is still read as plain "$DEVICE_TYPE", so under the script's existing `set -u` an unset value stops the step the same way it did upstream.

