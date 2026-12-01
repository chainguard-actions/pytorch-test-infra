<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--cross-repo-ci-relay-callback/v20261130-235633

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--cross-repo-ci-relay-callback/v20261130-235633** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

The composite step uses 'actions/github-script@v9'. That is a mutable tag, not a full 40-character commit SHA.

Locations:

- `action.yml:176`

### script-injection (severity: high)

Sub-rule (a): an expression is put straight into the run: command: `run: python3 "${{ github.action_path }}/report_callback.py"`. Pass it in through env (for example ACTION_PATH: ${{ github.action_path }}) and use "$ACTION_PATH", or use the built-in "$GITHUB_ACTION_PATH".

Locations:

- `action.yml:231`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection

**Notes:**

Both findings are fixed in action.yml. I haven't run the action to test it.

1. unpinned-uses: `actions/github-script@v9` now points to its full commit SHA, 3a2844b7e9c422d3c10d287c895573f7108da1b3, with `# v9` kept as a comment. I got the SHA from the lookup tool rather than writing it by hand.
2. script-injection: the callback step no longer puts `${{ github.action_path }}` straight into its shell command. It now runs `python3 "$GITHUB_ACTION_PATH/report_callback.py"`, using the variable the runner already provides. The step uses bash, so this is the right way to reference it.

