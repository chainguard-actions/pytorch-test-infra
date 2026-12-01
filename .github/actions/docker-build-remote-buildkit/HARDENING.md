<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--docker-build-remote-buildkit/v20261130-235633

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--docker-build-remote-buildkit/v20261130-235633** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

The composite step writes a value built from the untrusted `inputs.tags` input (passed in through the TAGS env var) to $GITHUB_OUTPUT with `echo "image=${first_tag}" >> "${GITHUB_OUTPUT}"`. The required sanitization `printf '%s' "$first_tag" | tr -d '\n\r'` is not applied right before the write. The value is cleaned earlier: each line is read separately and passed through `echo | tr -d '[:space:]'`, which removes newlines. That earlier cleanup is not the required pattern, though. Fix: add `first_tag=$(printf '%s' "$first_tag" | tr -d '\n\r')` just before the write.

Locations:

- `action.yml:119`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection

**Notes:**

Added first_tag=$(printf '%s' "$first_tag" | tr -d '\n\r') immediately before writing image=... to $GITHUB_OUTPUT in action.yml.

