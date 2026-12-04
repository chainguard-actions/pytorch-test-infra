<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261203-172100

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261203-172100** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Two composite steps in action.yml use a branch ref instead of a full 40-character commit SHA: line 31 `uses: pytorch/test-infra/.github/actions/setup-uv@main` and line 115 `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`. Whoever controls that branch can change the code these steps run. Pin each one to a commit SHA, e.g. `@<40-hex-sha> # main`.

Locations:

- `action.yml:31`
- `action.yml:115`

### github-env-injection (severity: high)

The 'Install dependencies' step writes `echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV`. RUNNER_TEMP is an inherited process env var that this run: script reads but does not set, and the value is not first passed through `printf '%s' ... | tr -d '\n\r'` before it is written to $GITHUB_ENV. Fix: compute `safe=$(printf '%s' "${RUNNER_TEMP}/benchmark-upload-venv" | tr -d '\n\r')` and then `echo "VIRTUAL_ENV=$safe" >> "$GITHUB_ENV"`.

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned setup-uv and get-workflow-job-id to pytorch/test-infra@21c03f0ca508d4b521a31c3805e190e71db57c9f, the upstream commit this version was built from, so the sub-actions match the release. Kept '# main' as a comment. The VIRTUAL_ENV value now has newlines stripped with printf | tr -d '\n\r' before it is written to the quoted "$GITHUB_ENV". Not tested.

