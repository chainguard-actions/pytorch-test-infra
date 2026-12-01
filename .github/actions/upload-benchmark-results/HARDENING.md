<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261118-220128

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261118-220128** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has composite steps that point to a branch instead of a full commit SHA: `uses: pytorch/test-infra/.github/actions/setup-uv@main` (line 31) and `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main` (line 115). Pin both to a 40-character commit SHA.

Locations:

- `action.yml:31`
- `action.yml:115`

### github-env-injection (severity: high)

In the 'Install dependencies' step, `echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV` writes to $GITHUB_ENV using RUNNER_TEMP, a process env var the composite script inherits rather than sets itself. Under this check, inherited env is treated as workflow-controlled. Normally the runner sets RUNNER_TEMP, so the real risk is low, but the value is not passed through `printf '%s' ... | tr -d '\n\r'` before the write, and the $GITHUB_ENV path is not quoted. Fix: compute `safe=$(printf '%s' "$VIRTUAL_ENV" | tr -d '\n\r')` and write `echo "VIRTUAL_ENV=$safe" >> "$GITHUB_ENV"`.

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned setup-uv and get-workflow-job-id, which pointed at pytorch/test-infra@main, to upstream commit bd1d492a2fc0fbc2310fe4ebc4c4250abdbbf25c (# v20261118-220128). This is the commit this version was built from, and lookup_action_sha confirmed it exists. The VIRTUAL_ENV write to $GITHUB_ENV now strips newlines with printf | tr -d '\n\r' and quotes "$GITHUB_ENV". I made two small changes beyond the findings in the same file: quoted "$GITHUB_ENV" in the DEVICE_NAME write, and stripped newlines from DEVICE_TYPE before writing it. Under set -u an unset DEVICE_TYPE still stops the step, as it did before. Nothing has been run or tested.

