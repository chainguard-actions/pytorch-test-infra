<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261208-194157

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261208-194157** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Two composite action steps in action.yml point to a mutable branch instead of a full 40-character commit SHA: 'uses: pytorch/test-infra/.github/actions/setup-uv@main' (line 31) and 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main' (line 112). The get-workflow-job-id step is also given the github-token input.

Locations:

- `action.yml:31`
- `action.yml:112`

### github-env-injection (severity: high)

The 'Install dependencies' step writes 'echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV'. RUNNER_TEMP is an inherited process env var that this script reads but does not set, and it is written to GITHUB_ENV without first running printf '%s' ... | tr -d '\n\r'. The runner normally sets this variable, so the real risk is low, but the check's strict rule for inherited env vars still applies. Fix: safe=$(printf '%s' "${RUNNER_TEMP}/benchmark-upload-venv" | tr -d '\n\r'); echo "VIRTUAL_ENV=$safe" >> "$GITHUB_ENV".

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

I fixed both findings in action.yml.

- **unpinned-uses:** The `setup-uv` and `get-workflow-job-id` sub-action steps were tracking the `main` branch. Both now point at commit 70bf554f944e7dd59dcf2045c088a16dbc1c3fca, with a `# main` comment kept for readability. That is the upstream commit this mirror version was built from. I used lookup_action_sha to confirm it exists in pytorch/test-infra. Pinning to it means the sub-actions run the code that matches this release, not whatever `main` holds today.
- **github-env-injection:** In the Install dependencies step, the venv path built from `RUNNER_TEMP` now has newline and carriage-return characters stripped (`printf '%s' ... | tr -d '\n\r'`) before it is written to `GITHUB_ENV`. I also quoted `"$GITHUB_ENV"`. The value written is the same path as before; only the write is sanitised.

I haven't run the action after these edits.

