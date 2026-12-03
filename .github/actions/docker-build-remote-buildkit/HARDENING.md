<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--docker-build-remote-buildkit/v20261203-022143

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--docker-build-remote-buildkit/v20261203-022143** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

In the composite step 'Build and push with remote BuildKit', a value taken from untrusted input (inputs.tags, passed in through the TAGS env var) is written to $GITHUB_OUTPUT: `echo "image=${first_tag}" >> "${GITHUB_OUTPUT}"` (line 110). The value is partly cleaned earlier, at line 101: `tag="$(echo "${tag}" | tr -d '[:space:]')"` removes all whitespace, including newlines. But the required step, `printf '%s' ... | tr -d '\n\r'`, is not run right before the write, so the check fails. Fix: add `safe=$(printf '%s' "$first_tag" | tr -d '\n\r')` just before the write and write `image=$safe` instead.

Locations:

- `action.yml:110`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection

**Notes:**

Added safe=$(printf '%s' "$first_tag" | tr -d '\n\r') right before the $GITHUB_OUTPUT write in action.yml and now write image=${safe}. Behavior stays the same because first_tag already had its whitespace removed.

