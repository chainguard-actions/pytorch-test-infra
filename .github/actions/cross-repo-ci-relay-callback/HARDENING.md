<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--cross-repo-ci-relay-callback/v20261214-225716

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--cross-repo-ci-relay-callback/v20261214-225716** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

The composite action step pins its action to a version tag instead of a full 40-character commit SHA: `uses: actions/github-script@v9`. Whoever controls that tag can change the code it points to, so pin it to a commit SHA (with the tag as a comment).

Locations:

- `action.yml:187`

### script-injection (severity: high)

Sub-rule (a): a GitHub Actions expression is written directly inside a run: script. Offending line: `run: python3 "${{ github.action_path }}/report_callback.py"`. Pass the path through an env var such as GITHUB_ACTION_PATH and use it quoted: `python3 "$GITHUB_ACTION_PATH/report_callback.py"`.

Locations:

- `action.yml:243`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection

**Notes:**

Pinned actions/github-script@v9 to 3a2844b7e9c422d3c10d287c895573f7108da1b3 (# v9). Replaced ${{ github.action_path }} in the run: script with the runner-provided $GITHUB_ACTION_PATH, quoted (bash step).

