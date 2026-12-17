<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--cross-repo-ci-relay-callback/v20261217-001248

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--cross-repo-ci-relay-callback/v20261217-001248** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml references a composite step action by a mutable tag instead of a full 40-character commit SHA: `uses: actions/github-script@v9`.

Locations:

- `action.yml:176`

### script-injection (severity: high)

Sub-rule (a): a GitHub Actions expression is placed directly inside a run: command in the 'Send callback to relay server' step: `run: python3 "${{ github.action_path }}/report_callback.py"`. Move it into an env var (or use the runner's $GITHUB_ACTION_PATH) and reference it as "$GITHUB_ACTION_PATH/report_callback.py".

Locations:

- `action.yml:230`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection

**Notes:**

Pinned actions/github-script@v9 to its full commit SHA 3a2844b7e9c422d3c10d287c895573f7108da1b3, with '# v9' kept as a comment. In the 'Send callback to relay server' step (shell: bash), replaced the inline ${{ github.action_path }} expression with the runner's "$GITHUB_ACTION_PATH", which points to the same directory. No other changes, and nothing was run to test them.

