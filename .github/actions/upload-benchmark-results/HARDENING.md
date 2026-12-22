<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261221-213042

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261221-213042** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Composite action steps use actions referenced by a mutable branch instead of a 40-char commit SHA: 'uses: pytorch/test-infra/.github/actions/setup-uv@main' (line 31) and 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main' (line 124).

Locations:

- `action.yml:31`
- `action.yml:124`

### github-env-injection (severity: medium)

Step 'Install dependencies' writes a value derived from the inherited process env var RUNNER_TEMP (not computed in the script) to $GITHUB_ENV without sanitization: echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV. The check treats this as workflow-controlled, and a value with newlines could add extra environment variables. Rated medium rather than the check's default high because the runner normally sets RUNNER_TEMP. Fix: safe=$(printf '%s' "$RUNNER_TEMP" | tr -d '\n\r') before the write, and quote "$GITHUB_ENV".

Locations:

- `action.yml:42`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned the two pytorch/test-infra sub-actions, setup-uv and get-workflow-job-id, to the full commit b26d015a5fc59d5d56a6817ea748886340aa3aa9 instead of @main. That is the upstream commit this version was built from, and I checked it resolves with lookup_action_sha. In 'Install dependencies', RUNNER_TEMP now has CR/LF stripped before it is written to $GITHUB_ENV, and $GITHUB_ENV is quoted. Nothing else changed. I didn't run the action after the edits.

