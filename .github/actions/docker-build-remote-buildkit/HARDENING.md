<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--docker-build-remote-buildkit/v20261208-132919

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--docker-build-remote-buildkit/v20261208-132919** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

The step 'Build and push with remote BuildKit' writes a value taken from inputs.tags to $GITHUB_OUTPUT: `echo "image=${first_tag}" >> "${GITHUB_OUTPUT}"`. Here first_tag comes from the TAGS env var (inputs.tags). The value is read one line at a time and passed through `tr -d '[:space:]'`, so in practice it should not contain newlines. Even so, the required sanitization step (`printf '%s' "$first_tag" | tr -d '\n\r'`) is not applied right before the write, so this does not meet the check's PASS criterion.

Locations:

- `action.yml:109`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection

**Notes:**

In action.yml, first_tag now goes through printf '%s' | tr -d '\n\r' just before it is written to $GITHUB_OUTPUT. Nothing changes for real tags: they already have whitespace stripped. The step runs under set -euo pipefail, so a failure in this pipeline still stops the step.

