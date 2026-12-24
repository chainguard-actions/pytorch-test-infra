<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--greenlight-config-check/v20261223-191820

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--greenlight-config-check/v20261223-191820** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml composite step references an action by mutable branch ref instead of a 40-char commit SHA: `uses: pytorch/test-infra/.github/actions/setup-uv@main`.

Locations:

- `action.yml:22`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses

**Notes:**

Pinned pytorch/test-infra/.github/actions/setup-uv from @main to upstream_commit f2fdb6c091426b150006c620ec46df6d1c252e55 (same test-infra commit this action was built from), with '# main' comment.

