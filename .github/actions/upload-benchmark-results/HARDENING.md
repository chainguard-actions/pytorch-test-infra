<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261214-225716

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261214-225716** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Composite action steps use mutable branch refs instead of full 40-char commit SHAs: line 31 'uses: pytorch/test-infra/.github/actions/setup-uv@main' and line 115 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main'.

Locations:

- `action.yml:31`
- `action.yml:115`

### github-env-injection (severity: high)

The 'Install dependencies' step writes a value built from the inherited process env var RUNNER_TEMP to $GITHUB_ENV without first running it through printf '%s' ... | tr -d '\n\r': 'echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV'. The run: script reads RUNNER_TEMP but never sets it, so under rule (e) it counts as workflow-controlled. Fix: run the value through printf '%s' ... | tr -d '\n\r' before writing it, and quote "$GITHUB_ENV".

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned setup-uv and get-workflow-job-id, which pointed at @main, to d498b68dfa76fc38e4e382eddf4fd0ccc529a4c8. That is the upstream commit this version was built from, and lookup_action_sha confirmed it exists. The VIRTUAL_ENV value from RUNNER_TEMP now goes through printf '%s' | tr -d '\n\r' before it is written to the env file, and "$GITHUB_ENV" is quoted. I also did the same for DEVICE_TYPE, which is built from command output, and quoted "$GITHUB_ENV" in the DEVICE_NAME write. Neither was in the findings. Nothing was run to test the changes.

