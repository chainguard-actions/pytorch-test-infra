<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--cross-repo-ci-relay-callback/v20261215-213929

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--cross-repo-ci-relay-callback/v20261215-213929** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml uses a mutable tag instead of a full 40-character commit SHA: `uses: actions/github-script@v9`.

Locations:

- `action.yml:176`

### script-injection (severity: high)

Sub-rule (a): a GitHub Actions expression is placed directly inside the run: shell command: `run: python3 "${{ github.action_path }}/report_callback.py"`. Use the GITHUB_ACTION_PATH env var instead, e.g. `python3 "$GITHUB_ACTION_PATH/report_callback.py"`.

Locations:

- `action.yml:231`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection

**Notes:**

Pinned actions/github-script@v9 to its full commit SHA 3a2844b7e9c422d3c10d287c895573f7108da1b3, keeping '# v9' as a comment. In the bash step, replaced the inline ${{ github.action_path }} with "$GITHUB_ACTION_PATH", which the runner sets for every step. Nothing was run to test it.

