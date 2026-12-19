<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--greenlight-config-check/v20261219-021841

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--greenlight-config-check/v20261219-021841** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Composite step references an action by mutable branch ref instead of a 40-char commit SHA: `uses: pytorch/test-infra/.github/actions/setup-uv@main`.

Locations:

- `action.yml:21`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses

**Notes:**

Pinned pytorch/test-infra/.github/actions/setup-uv to commit e49e3d24fdbb41217036a885c22f9519065dec5c (# main). This is the upstream commit this action version was built from, and I confirmed it exists with lookup_action_sha. It keeps setup-uv on the same test-infra code as this action instead of whatever main points to later. Nothing has been run to test the change.

