<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--update-commit-hash/v20261223-191820

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--update-commit-hash/v20261223-191820** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the step 'Checkout the target repo' puts GitHub expressions straight into a run: script: `git clone https://github.com/${{ inputs.repo-owner }}/${{ inputs.repo-name }}.git --quiet`. The input values are pasted into the shell script before bash runs it, so shell metacharacters in them can run commands. Fix: pass the values through env: (for example REPO_OWNER and REPO_NAME) and use them double-quoted.

Locations:

- `action.yml:61`

### unpinned-uses (severity: high)

These composite steps use version tags, not full commit SHAs: `uses: actions/checkout@v4` (twice) and `uses: actions/setup-python@v5`.

Locations:

- `action.yml:47`
- `action.yml:54`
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

Pinned both actions/checkout@v4 uses to 11d5960a326750d5838078e36cf38b85af677262 and actions/setup-python@v5 to a26af69be951a213d495a4c3e4e4022e16d87065, keeping the tag in a comment. In the 'Checkout the target repo' step, inputs.repo-owner and inputs.repo-name now come in through env: as REPO_OWNER and REPO_NAME, and the git clone URL uses them inside double quotes. No other changes. Nothing was run or tested.

