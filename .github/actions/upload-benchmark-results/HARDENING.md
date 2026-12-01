<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261125-223308

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261125-223308** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has composite steps that point to a mutable branch instead of a full 40-character commit SHA: 'uses: pytorch/test-infra/.github/actions/setup-uv@main' and 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main'. Pin both to a commit SHA.

Locations:

- `action.yml:31`
- `action.yml:119`

### github-env-injection (severity: high)

In the 'Install dependencies' step, the line 'echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV' writes $RUNNER_TEMP to $GITHUB_ENV. RUNNER_TEMP is an inherited process env var that this run: script reads but does not set, so it counts as untrusted. It is written without the printf '%s' ... | tr -d '\n\r' sanitization step. A value containing newlines could add arbitrary environment variables. Sanitize it into a local variable first, then write that, and quote "$GITHUB_ENV".

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

I fixed both findings in action.yml.

- unpinned-uses: The setup-uv and get-workflow-job-id steps now point at commit d50cbade0e174f113111122f50b7a814b9b4c61d instead of the `main` branch, with a `# main` comment kept for readability. That's the upstream_commit this mirror version was built from, and I confirmed the SHA with lookup_action_sha.
- github-env-injection: The VIRTUAL_ENV value is now put in a local variable and run through `printf '%s' ... | tr -d '\n\r'` before it's written, and `$GITHUB_ENV` is now quoted.

I also changed two lines the findings didn't flag. The DEVICE_TYPE value written to `$GITHUB_ENV` comes from command output, so I strip newlines from it the same way. On the DEVICE_NAME write, I only added quotes around `$GITHUB_ENV`. Nothing has been run or tested since the edits.

