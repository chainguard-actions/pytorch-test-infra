<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261208-223425

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261208-223425** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Two composite steps in action.yml point at a mutable branch instead of a full 40-character commit SHA: line 31 `uses: pytorch/test-infra/.github/actions/setup-uv@main` and line 115 `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`.

Locations:

- `action.yml:31`
- `action.yml:115`

### github-env-injection (severity: high)

The 'Install dependencies' step writes `echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV` without first passing the value through `printf '%s' ... | tr -d '\n\r'`. RUNNER_TEMP is a process env var this run: script reads but does not set. The check treats any such var in a composite action as workflow-controlled, so it must be sanitized before it is written to $GITHUB_ENV. $GITHUB_ENV is also left unquoted on this line.

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned the two pytorch/test-infra sub-actions (setup-uv and get-workflow-job-id) to 007f711fb87430f98e598615af3e9c70580668a6. That is the request's upstream_commit, the same test-infra commit this action was built from, and each line keeps a '# main' comment. I did not look up where main points now. In 'Install dependencies', the VIRTUAL_ENV path now goes through printf | tr -d '\n\r' before it is written, and $GITHUB_ENV is quoted. Two extra changes nobody asked for: the DEVICE_TYPE value written to $GITHUB_ENV gets the same newline stripping, and the DEVICE_NAME and DEVICE_TYPE lines now quote $GITHUB_ENV. I didn't run anything to test these changes.

