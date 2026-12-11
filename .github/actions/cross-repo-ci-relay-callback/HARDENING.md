<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--cross-repo-ci-relay-callback/v20261210-213405

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--cross-repo-ci-relay-callback/v20261210-213405** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

The composite step pins a third-party action to a mutable tag, not a full 40-character commit SHA: `uses: actions/github-script@v9`. Whoever controls that tag can change the code this action runs. Pin it to a commit SHA and keep the tag as a comment.

Locations:

- `action.yml:184`

### script-injection (severity: high)

Rule (a): a GitHub Actions expression is placed directly inside a run: script. Offending line: `run: python3 "${{ github.action_path }}/report_callback.py"`. Move the value into an env: variable and use it double-quoted, or use the GITHUB_ACTION_PATH variable the runner already sets: `python3 "$GITHUB_ACTION_PATH/report_callback.py"`.

Locations:

- `action.yml:240`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection

**Notes:**

Pinned actions/github-script to 3a2844b7e9c422d3c10d287c895573f7108da1b3 (the commit v9 points to) and kept '# v9' as a comment. The python3 callback step now uses the runner-set $GITHUB_ACTION_PATH instead of the inline github.action_path expression. Nothing was run or tested after these edits.

