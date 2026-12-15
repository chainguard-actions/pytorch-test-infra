<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--greenlight-config-check/v20261214-225716

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--greenlight-config-check/v20261214-225716** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has a composite step that references an action by branch instead of a full 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/setup-uv@main`. If that branch changes, different code runs in this action, so pin the reference to a commit SHA.

Locations:

- `action.yml:21`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses

**Notes:**

Pinned pytorch/test-infra/.github/actions/setup-uv from @main to d498b68dfa76fc38e4e382eddf4fd0ccc529a4c8, the same pytorch/test-infra commit this action version was built from. That keeps setup-uv in step with the GreenLight code the action runs. The '# main' comment marks where the ref came from.

