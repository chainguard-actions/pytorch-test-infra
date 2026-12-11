<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--update-commit-hash/v20261210-213405

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--update-commit-hash/v20261210-213405** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the 'Checkout the target repo' step puts expressions straight into the run: script: `git clone https://github.com/${{ inputs.repo-owner }}/${{ inputs.repo-name }}.git --quiet`. Pass these values through env: variables and quote them, e.g. "https://github.com/${REPO_OWNER}/${REPO_NAME}.git".

Locations:

- `action.yml:63`

### unpinned-uses (severity: high)

These composite steps use a version tag instead of a full commit SHA: `uses: actions/checkout@v4` (twice) and `uses: actions/setup-python@v5`.

Locations:

- `action.yml:48`
- `action.yml:55`
- `action.yml:65`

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

**Fixes applied:** script-injection, static-inline-injection, unpinned-uses

**Notes:**

Both actions/checkout@v4 steps are now pinned to 11d5960a326750d5838078e36cf38b85af677262 and actions/setup-python@v5 to a26af69be951a213d495a4c3e4e4022e16d87065, with the tag kept as a comment. These SHAs came from lookup_action_sha. In the 'Checkout the target repo' step, inputs.repo-owner and inputs.repo-name now come in through the step's env: as REPO_OWNER and REPO_NAME, and the clone URL is double-quoted. Nothing was run to test this.

