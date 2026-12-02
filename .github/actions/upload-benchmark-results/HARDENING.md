<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261109-192709

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261109-192709** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Two composite steps pull in actions by a branch name instead of a full 40-character commit SHA: 'uses: pytorch/test-infra/.github/actions/setup-uv@main' and 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main'. Whoever controls the main branch can change the code this action runs. Pin both to a commit SHA.

Locations:

- `action.yml:31`
- `action.yml:118`

### github-env-injection (severity: high)

The 'Install dependencies' step writes a value built from an inherited environment variable to $GITHUB_ENV with no newline stripping: echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV. The script reads RUNNER_TEMP but never sets it. A composite action inherits its environment from the calling workflow, so this check treats the value as untrusted. Strip newlines first, e.g. safe=$(printf '%s' "${RUNNER_TEMP}/benchmark-upload-venv" | tr -d '\n\r'), then write "VIRTUAL_ENV=$safe" to "$GITHUB_ENV".

Locations:

- `action.yml:42`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned the setup-uv and get-workflow-job-id sub-actions from @main to the upstream commit 0569df511711f70601c984fe3a93dac324afc9ce (# v20261109-192709). I confirmed with lookup_action_sha that this commit exists in pytorch/test-infra. It is the commit this action version was built from, so both sub-actions now run the same code as the action itself. In 'Install dependencies', the VIRTUAL_ENV path now has newlines stripped (printf | tr -d '\n\r') before it is written to $GITHUB_ENV, and $GITHUB_ENV is now quoted. Nothing was run to test these changes.

