<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--update-commit-hash/v20261203-022143

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--update-commit-hash/v20261203-022143** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a) violated: in the 'Checkout the target repo' step, the action inputs are placed directly into the run: script. Offending line: `git clone https://github.com/${{ inputs.repo-owner }}/${{ inputs.repo-name }}.git --quiet`. Fix: move them into env: variables (e.g. REPO_OWNER, REPO_NAME) and reference them in double quotes: "https://github.com/${REPO_OWNER}/${REPO_NAME}.git".

Locations:

- `action.yml:61`

### unpinned-uses (severity: high)

These composite steps use version tags instead of full 40-character commit SHAs: `uses: actions/checkout@v4` (line 45), `uses: actions/checkout@v4` (line 52), `uses: actions/setup-python@v5` (line 63).

Locations:

- `action.yml:45`
- `action.yml:52`
- `action.yml:63`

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

Moved inputs.repo-owner and inputs.repo-name in the 'Checkout the target repo' step into env: as REPO_OWNER and REPO_NAME. The clone URL now uses them in double quotes. Pinned both actions/checkout@v4 steps to 11d5960a326750d5838078e36cf38b85af677262 and actions/setup-python@v5 to a26af69be951a213d495a4c3e4e4022e16d87065, keeping the tag as a trailing comment. I didn't run a new analysis pass or test the action.

