<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--docker-build-remote-buildkit/v20261130-221525

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--docker-build-remote-buildkit/v20261130-221525** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

action.yml step 'Build and push with remote BuildKit' writes `echo "image=${first_tag}" >> "${GITHUB_OUTPUT}"`. `first_tag` comes from the untrusted `inputs.tags` (through the TAGS env var). Each tag is read one line at a time and passed through `echo | tr -d '[:space:]'`, so newlines are already removed in practice. However, the required sanitization pipeline `printf '%s' "$first_tag" | tr -d '\n\r'` is not applied right before the write, as this check demands. Add `safe=$(printf '%s' "$first_tag" | tr -d '\n\r')` and write `image=$safe` instead.

Locations:

- `action.yml:114`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection

**Notes:**

In action.yml, the 'Build and push with remote BuildKit' step now cleans first_tag right before it is written to GITHUB_OUTPUT. It runs safe=$(printf '%s' "$first_tag" | tr -d '\n\r') and writes image=${safe} in place of the raw value. Nothing else in the step changed. As the finding notes, the tag loop already removed whitespace, so the output value is the same as before. I made the edit only and did not run the action or any tests.

