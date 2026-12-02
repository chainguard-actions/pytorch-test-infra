<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261201-180602

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261201-180602** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has composite steps whose uses: refs point at a branch, not a 40-character commit SHA: line 31 'uses: pytorch/test-infra/.github/actions/setup-uv@main' and line 119 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main'. Pin both to a full commit SHA.

Locations:

- `action.yml:31`
- `action.yml:119`

### github-env-injection (severity: high)

The 'Install dependencies' step writes `echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV`. RUNNER_TEMP is a process env var that this run: script reads but does not set itself, so the check treats it as untrusted. It is written to $GITHUB_ENV without the `printf '%s' ... | tr -d '\n\r'` sanitization step. Fix: `safe=$(printf '%s' "${RUNNER_TEMP}/benchmark-upload-venv" | tr -d '\n\r'); echo "VIRTUAL_ENV=$safe" >> "$GITHUB_ENV"`.

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned setup-uv and get-workflow-job-id to pytorch/test-infra@84353f0b40fa26bb5870b9c93a2f1d1939d432d3 (the upstream commit this mirror was built from, so both sub-actions match the version of this action, checked with lookup_action_sha), keeping a '# main' comment. The VIRTUAL_ENV value is now cleaned with printf | tr -d '\n\r' before it is written to the quoted "$GITHUB_ENV".

