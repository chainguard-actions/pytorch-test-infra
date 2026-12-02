<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--cross-repo-ci-relay-callback/v20261201-180602

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--cross-repo-ci-relay-callback/v20261201-180602** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

The composite action step 'Mint OIDC token' uses a mutable tag instead of a full 40-character commit SHA: `uses: actions/github-script@v9`.

Locations:

- `action.yml:189`

### script-injection (severity: high)

Sub-rule (a): a GitHub Actions expression is placed directly inside a run: script in the step 'Send callback to relay server': `run: python3 "${{ github.action_path }}/report_callback.py"`. Move it into the step's env: block (e.g. ACTION_PATH: ${{ github.action_path }}) and use "$ACTION_PATH" instead, or use the built-in "$GITHUB_ACTION_PATH" variable.

Locations:

- `action.yml:242`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection

**Notes:**

Pinned actions/github-script to the full commit SHA 3a2844b7e9c422d3c10d287c895573f7108da1b3, with a '# v9' comment so the tag stays readable. In the 'Send callback to relay server' step, replaced the inline github.action_path expression with the runner's built-in $GITHUB_ACTION_PATH variable. That step runs under bash, so the variable works as written. Nothing was run to test the change.

