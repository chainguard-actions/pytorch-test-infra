<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--update-commit-hash/v20261215-021312

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--update-commit-hash/v20261215-021312** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml pins actions to version tags, not full commit SHAs: 'uses: actions/checkout@v4' (line 45), 'uses: actions/checkout@v4' (line 52), 'uses: actions/setup-python@v5' (line 63).

Locations:

- `action.yml:45`
- `action.yml:52`
- `action.yml:63`

### script-injection (severity: high)

Sub-rule (a): expressions are placed straight into the run: script of the 'Checkout the target repo' step: 'git clone https://github.com/${{ inputs.repo-owner }}/${{ inputs.repo-name }}.git --quiet'. Fix: move inputs.repo-owner and inputs.repo-name into env: variables and use them double-quoted (e.g. "https://github.com/${REPO_OWNER}/${REPO_NAME}.git").

Locations:

- `action.yml:61`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.repo-owner }}" appears directly in run: block of step "Checkout the target repo"; move to env: map

Locations:

- `action.yml:61`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.repo-name }}" appears directly in run: block of step "Checkout the target repo"; move to env: map

Locations:

- `action.yml:61`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection, static-inline-injection

**Notes:**

I pinned actions/checkout to commit 11d5960a326750d5838078e36cf38b85af677262 (v4) in both places and actions/setup-python to commit a26af69be951a213d495a4c3e4e4022e16d87065 (v5). Both SHAs came from lookup_action_sha. In the 'Checkout the target repo' step, inputs.repo-owner and inputs.repo-name now come in through env: as REPO_OWNER and REPO_NAME, and the git clone URL uses them double-quoted. Nothing was run or tested after the edits.

