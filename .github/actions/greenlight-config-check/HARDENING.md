<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--greenlight-config-check/v20261218-182821

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--greenlight-config-check/v20261218-182821** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

The composite action step pins a reference to a mutable branch instead of a full 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/setup-uv@main`. Replace it with the full commit SHA, for example `@<sha> # main`.

Locations:

- `action.yml:21`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses

**Notes:**

Pinned pytorch/test-infra/.github/actions/setup-uv to e3b59b3be45ff642a9839a7295dac160e90676f5 (# main). This is upstream_commit, the same test-infra commit this action release was built from, so setup-uv stays in sync with the rest of the release. Current main (e49e3d24...) is newer code than this release. Pinning to it would have pulled in setup-uv changes the release never shipped with.

