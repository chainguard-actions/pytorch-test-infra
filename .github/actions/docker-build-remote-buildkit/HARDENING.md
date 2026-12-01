<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--docker-build-remote-buildkit/v20261201-041850

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--docker-build-remote-buildkit/v20261201-041850** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

The 'Build and push with remote BuildKit' step writes `echo "image=${first_tag}" >> "${GITHUB_OUTPUT}"`. `first_tag` comes from the untrusted `inputs.tags` (through the TAGS env var). The value is split line by line with `read -r` and stripped with `tr -d '[:space:]'` inside the loop, which removes newlines in practice. However, the required sanitization step (`printf '%s' "$first_tag" | tr -d '\n\r'`) is not applied immediately before the write to GITHUB_OUTPUT, so the check fails as written. Fix: add `safe=$(printf '%s' "$first_tag" | tr -d '\n\r')` and write `image=$safe` instead.

Locations:

- `action.yml:113`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection

**Notes:**

Sanitized first_tag with printf '%s' | tr -d '\n\r' into safe_first_tag right before writing image= to GITHUB_OUTPUT in action.yml. The step runs under set -euo pipefail, so a failure is still reported.

