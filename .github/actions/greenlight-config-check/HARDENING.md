<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--greenlight-config-check/v20261217-001248

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--greenlight-config-check/v20261217-001248** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

The composite step references an action by a branch, not a full 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/setup-uv@main`. Whoever controls the `main` branch can change the code that runs. Pin it to a commit SHA.

Locations:

- `action.yml:21`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses

**Notes:**

Pinned pytorch/test-infra/.github/actions/setup-uv from @main to commit 0d7f1347ad1d1cdf05dd569b8df193ec051778f7, the same upstream commit this action was built from, so setup-uv now matches the GreenLight code the action ships with. Nothing else in action.yml was changed.

