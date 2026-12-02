<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--check-disk-space/v20261201-180602

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--check-disk-space/v20261201-180602** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): the input minimum-available-space-in-gb comes in through env var MINIMUM_AVAILABLE_SPACE_IN_GB, and the script expands it unquoted inside bash arithmetic: `MINIMUM_AVAILABLE_SPACE_IN_KB=$(($MINIMUM_AVAILABLE_SPACE_IN_GB * 1024 * 1024))`. Bash evaluates arithmetic expressions, so a value like `a[$(cmd)]` runs a command. Check that the value is numeric first (e.g. `[[ "$MINIMUM_AVAILABLE_SPACE_IN_GB" =~ ^[0-9]+$ ]] || exit 1`), then use the quoted variable name inside the arithmetic.

Locations:

- `action.yml:28`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Fixed in action.yml. Before the check function runs, the step now checks that MINIMUM_AVAILABLE_SPACE_IN_GB matches ^[0-9]+$ and exits with an error if it doesn't. The function runs inside a command substitution, so the check is placed outside it, where its exit 1 actually stops the step. The arithmetic now reads $((10#${MINIMUM_AVAILABLE_SPACE_IN_GB} * 1024 * 1024)). The 10# makes a value with leading zeros such as '08' count as decimal instead of octal. This is stricter than upstream: a decimal value like 1.5 is now rejected with a clear error. Upstream's arithmetic couldn't handle such a value either, so the step most likely passed without checking anything. Not tested.

