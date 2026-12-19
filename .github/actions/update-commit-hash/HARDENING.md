<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--update-commit-hash/v20261219-021841

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--update-commit-hash/v20261219-021841** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml points to actions by version tag instead of a full 40-character commit SHA. The failing lines are: `uses: actions/checkout@v4` (line 45), `uses: actions/checkout@v4` (line 52) and `uses: actions/setup-python@v5` (line 63).

Locations:

- `action.yml:45`
- `action.yml:52`
- `action.yml:63`

### script-injection (severity: high)

Sub-rule (a), direct expression interpolation. The 'Checkout the target repo' step puts input expressions straight into the run script: `git clone https://github.com/${{ inputs.repo-owner }}/${{ inputs.repo-name }}.git --quiet`. Whoever calls the action controls these inputs, and their values are pasted into the script before bash parses it, so shell metacharacters in them would run as commands. Fix: map the inputs to env variables (e.g. REPO_OWNER, REPO_NAME) and use them double-quoted: `git clone "https://github.com/${REPO_OWNER}/${REPO_NAME}.git" --quiet`.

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

All findings are fixed in hardened/action/action.yml. I haven't run the action to test the changes.

- **Pinned actions:** Both `actions/checkout@v4` steps now point to commit `11d5960a326750d5838078e36cf38b85af677262` (# v4), and `actions/setup-python@v5` points to `a26af69be951a213d495a4c3e4e4022e16d87065` (# v5). I got both SHAs from the action lookup tool.
- **Script injection:** In the 'Checkout the target repo' step, `inputs.repo-owner` and `inputs.repo-name` are now passed in through the step's `env:` block as `REPO_OWNER` and `REPO_NAME`. The clone command uses them inside double quotes: `git clone "https://github.com/${REPO_OWNER}/${REPO_NAME}.git" --quiet`. The clone itself works the same as before.

