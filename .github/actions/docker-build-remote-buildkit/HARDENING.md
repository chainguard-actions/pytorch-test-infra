<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--docker-build-remote-buildkit/v20261214-225716

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--docker-build-remote-buildkit/v20261214-225716** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

The step writes a value taken from inputs.tags (via the TAGS env var) to $GITHUB_OUTPUT with `echo "image=${first_tag}" >> "${GITHUB_OUTPUT}"`. The required sanitization `printf '%s' ... | tr -d '\n\r'` is not applied right before the write. The value is already cleaned earlier: it is split on newlines by `read -r` and passed through `echo "${tag}" | tr -d '[:space:]'`. So newline injection is very likely not possible in practice. It still does not match the required pattern. Fix: add `first_tag=$(printf '%s' "$first_tag" | tr -d '\n\r')` just before the write.

Locations:

- `action.yml:117`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection

**Notes:**

In action.yml, the first tag is now sanitized with printf '%s' | tr -d '\n\r' right before it is written as image= to $GITHUB_OUTPUT. The sanitized value goes into a new variable, so first_tag and all other logic stay as they were.

