<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261112-155209

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261112-155209** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has composite steps whose uses: refs point at a mutable branch, not a 40-character commit SHA: 'uses: pytorch/test-infra/.github/actions/setup-uv@main' (line 31) and 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main' (line 115). Pin both to a full commit SHA.

Locations:

- `action.yml:31`
- `action.yml:115`

### github-env-injection (severity: high)

The 'Install dependencies' composite step runs 'echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV'. RUNNER_TEMP is an inherited process env var that this run: script does not set, so under rule (e) it is workflow-controlled. It is written to $GITHUB_ENV without the printf '%s' ... | tr -d '\n\r' cleanup first. Clean the value before the write, and quote "$GITHUB_ENV".

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned setup-uv and get-workflow-job-id to pytorch/test-infra@6f7274a0eff04dd4f8ada574e4e144610cece2c8. That is the upstream commit this version was built from, and lookup_action_sha confirmed it. The '# main' comment keeps the original branch name visible. The VIRTUAL_ENV value is now cleaned with printf | tr -d '\n\r' before it is written to "$GITHUB_ENV", which is now quoted. Two changes beyond the findings: DEVICE_TYPE, which comes from command output, now has newlines stripped before its $GITHUB_ENV write, and the DEVICE_NAME write now uses a quoted "$GITHUB_ENV". Nothing was run or tested; a second analysis pass should confirm no findings remain.

