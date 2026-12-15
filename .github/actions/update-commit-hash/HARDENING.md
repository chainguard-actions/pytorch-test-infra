<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--update-commit-hash/v20261214-225716

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--update-commit-hash/v20261214-225716** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the 'Checkout the target repo' step puts input expressions straight into the run script: `git clone https://github.com/${{ inputs.repo-owner }}/${{ inputs.repo-name }}.git --quiet`. Move both values into env: and use them double-quoted.

Locations:

- `action.yml:63`

### unpinned-uses (severity: high)

Composite steps reference actions by tag instead of a full commit SHA: `uses: actions/checkout@v4` (line 50), `uses: actions/checkout@v4` (line 57), `uses: actions/setup-python@v5` (line 65).

Locations:

- `action.yml:50`
- `action.yml:57`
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

**Fixes applied:** script-injection, unpinned-uses, static-inline-injection

**Notes:**

Moved inputs.repo-owner and inputs.repo-name into the env: block of the 'Checkout the target repo' step. The git clone URL now uses them as REPO_OWNER and REPO_NAME, double-quoted. Pinned both actions/checkout steps to 11d5960a326750d5838078e36cf38b85af677262 (v4) and actions/setup-python to a26af69be951a213d495a4c3e4e4022e16d87065 (v5). Both SHAs came from lookup_action_sha. Nothing was run to test the changes.

