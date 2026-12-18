<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--cross-repo-ci-relay-callback/v20261218-031306

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--cross-repo-ci-relay-callback/v20261218-031306** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has a composite step that references an action by a mutable tag instead of a full 40-character commit SHA: `uses: actions/github-script@v9`.

Locations:

- `action.yml:207`

### script-injection (severity: high)

Rule (a), direct expression interpolation: the 'Send callback to relay server' step puts a ${{ }} expression straight into the run: command: `run: python3 "${{ github.action_path }}/report_callback.py"`. Use the runner-provided env var instead: `python3 "$GITHUB_ACTION_PATH/report_callback.py"`.

Locations:

- `action.yml:262`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection

**Notes:**

Pinned actions/github-script@v9 to 3a2844b7e9c422d3c10d287c895573f7108da1b3 (# v9). Replaced ${{ github.action_path }} in run: with the runner-provided $GITHUB_ACTION_PATH (bash step).

