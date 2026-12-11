<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--cross-repo-ci-relay-callback/v20261211-003156

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--cross-repo-ci-relay-callback/v20261211-003156** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml composite step references an action by a mutable tag instead of a full 40-character commit SHA: `uses: actions/github-script@v9`.

Locations:

- `action.yml:176`

### script-injection (severity: high)

Sub-rule (a): a GitHub Actions expression is placed directly inside a run: script. Offending line: `run: python3 "${{ github.action_path }}/report_callback.py"`. Pass the path through an env variable and quote it, or use the runner-provided "$GITHUB_ACTION_PATH", e.g. `run: python3 "$GITHUB_ACTION_PATH/report_callback.py"`.

Locations:

- `action.yml:235`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection

**Notes:**

Pinned actions/github-script to commit 3a2844b7e9c422d3c10d287c895573f7108da1b3, keeping '# v9' as a comment so the tag is still visible. The callback step now runs python3 "$GITHUB_ACTION_PATH/report_callback.py" in a bash step, so the ${{ github.action_path }} expression is no longer pasted into the script. Both edits are in action.yml. Nothing has been run yet; a fresh analysis pass should come back clean.

