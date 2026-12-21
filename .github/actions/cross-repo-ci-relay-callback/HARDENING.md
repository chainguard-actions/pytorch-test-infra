<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--cross-repo-ci-relay-callback/v20261218-182821

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--cross-repo-ci-relay-callback/v20261218-182821** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

The composite step points to a mutable tag, not a full 40-character commit SHA: `uses: actions/github-script@v9`. Whoever controls that tag could change the code this step runs. Pin it to a commit SHA, for example `actions/github-script@<sha> # v9`.

Locations:

- `action.yml:172`

### script-injection (severity: high)

Rule (a): an expression is placed directly inside a run: script. In the 'Send callback to relay server' step, the line `run: python3 "${{ github.action_path }}/report_callback.py"` puts `${{ github.action_path }}` straight into the shell command. Use the `$GITHUB_ACTION_PATH` env var instead: `run: python3 "$GITHUB_ACTION_PATH/report_callback.py"`.

Locations:

- `action.yml:223`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection

**Notes:**

Pinned actions/github-script@v9 to 3a2844b7e9c422d3c10d287c895573f7108da1b3 (# v9). Replaced ${{ github.action_path }} in the bash run: line with "$GITHUB_ACTION_PATH".

