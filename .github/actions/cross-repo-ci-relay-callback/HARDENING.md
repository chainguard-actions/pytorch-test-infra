<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--cross-repo-ci-relay-callback/v20261130-201607

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--cross-repo-ci-relay-callback/v20261130-201607** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml composite step uses a mutable tag instead of a full 40-char commit SHA: `uses: actions/github-script@v9`.

Locations:

- `action.yml:170`

### script-injection (severity: high)

Rule (a): a GitHub Actions expression is placed straight into a run: script: `run: python3 "${{ github.action_path }}/report_callback.py"`. Pass it through env (e.g. ACTION_PATH: ${{ github.action_path }}) and use "$ACTION_PATH" in the script, or use the runner-provided "$GITHUB_ACTION_PATH".

Locations:

- `action.yml:226`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection

**Notes:**

Pinned actions/github-script@v9 to commit 3a2844b7e9c422d3c10d287c895573f7108da1b3 (kept '# v9' as a comment). In the bash step, replaced the inline ${{ github.action_path }} with "$GITHUB_ACTION_PATH", which the runner sets itself, so no new env entry was needed.

