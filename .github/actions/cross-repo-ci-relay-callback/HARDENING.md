<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--cross-repo-ci-relay-callback/v20261201-041850

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--cross-repo-ci-relay-callback/v20261201-041850** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Composite action step uses a mutable tag instead of a 40-char commit SHA: `uses: actions/github-script@v9`.

Locations:

- `action.yml:172`

### script-injection (severity: high)

Rule (a): a GitHub Actions expression is placed straight into the run: command in the 'Send callback to relay server' step: `run: python3 "${{ github.action_path }}/report_callback.py"`. Use the GITHUB_ACTION_PATH env var instead: `python3 "$GITHUB_ACTION_PATH/report_callback.py"`.

Locations:

- `action.yml:227`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection

**Notes:**

Pinned actions/github-script@v9 to its commit SHA 3a2844b7e9c422d3c10d287c895573f7108da1b3 and kept '# v9' as a comment. The 'Send callback to relay server' step now runs python3 "$GITHUB_ACTION_PATH/report_callback.py" instead of putting the ${{ github.action_path }} expression in the command. That step uses bash, so the plain variable works. I haven't run the action to test the changes.

