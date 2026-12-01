<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--check-disk-space/v20261130-201607

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--check-disk-space/v20261130-201607** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b) violation: the env var MINIMUM_AVAILABLE_SPACE_IN_GB comes from inputs.minimum-available-space-in-gb, and the script expands it unquoted inside bash arithmetic: `MINIMUM_AVAILABLE_SPACE_IN_KB=$(($MINIMUM_AVAILABLE_SPACE_IN_GB * 1024 * 1024))`. Bash evaluates arithmetic expressions, so a value such as `a[$(cmd)]` can run commands. The value is controlled by the calling workflow. Check that it is a plain integer before using it, e.g. `[[ "$MINIMUM_AVAILABLE_SPACE_IN_GB" =~ ^[0-9]+$ ]] || exit 1`, and quote the expansion.

Locations:

- `action.yml:28`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Added a top-level check in action.yml so that minimum-available-space-in-gb must be a plain non-negative integer (^[0-9]+$). Any other value now fails the step before the input reaches bash arithmetic. The calculation also uses 10# now, so a value with a leading zero such as '08' is read as decimal and does not cause an octal parsing error. The variable is still passed in through env. This is stricter than upstream: before, a non-integer value only broke the size calculation inside the check's subshell, and the step could still pass. A decimal such as 6.5 is now rejected outright. No tests were run.

