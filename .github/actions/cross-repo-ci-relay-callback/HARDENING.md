<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--cross-repo-ci-relay-callback/v20261208-194157

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--cross-repo-ci-relay-callback/v20261208-194157** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has a composite step that refers to an action by a mutable tag instead of a full 40-character commit SHA: `uses: actions/github-script@v9`. Pin it to a commit SHA, for example `actions/github-script@<sha> # v9`.

Locations:

- `action.yml:171`

### script-injection (severity: high)

Rule (a), direct expression interpolation: the 'Send callback to relay server' step puts a GitHub Actions expression straight into its run: script: `run: python3 "${{ github.action_path }}/report_callback.py"`. Any `${{ ... }}` expression inside a run: block is a finding. Pass it through env instead, or use the shell variable `"$GITHUB_ACTION_PATH/report_callback.py"`.

Locations:

- `action.yml:227`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection

**Notes:**

Pinned actions/github-script@v9 to 3a2844b7e9c422d3c10d287c895573f7108da1b3 (# v9). Replaced ${{ github.action_path }} in the bash run: with "$GITHUB_ACTION_PATH".

