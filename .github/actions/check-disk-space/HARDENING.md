<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--check-disk-space/v20261208-223425

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--check-disk-space/v20261208-223425** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Sub-rule (b): the workflow-controlled env var MINIMUM_AVAILABLE_SPACE_IN_GB (from inputs.minimum-available-space-in-gb) is expanded unquoted inside bash arithmetic: `MINIMUM_AVAILABLE_SPACE_IN_KB=$(($MINIMUM_AVAILABLE_SPACE_IN_GB * 1024 * 1024))`. Bash evaluates the expanded text as an arithmetic expression, and a value like `a[$(cmd)]` runs cmd through array-subscript evaluation. Fix: check that the value is numeric first (e.g. `[[ "$MINIMUM_AVAILABLE_SPACE_IN_GB" =~ ^[0-9]+$ ]] || exit 1`), then use it in the arithmetic.

Locations:

- `action.yml:28`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Fixed the script-injection finding in action.yml. I haven't run the action to test it.

The step now checks `MINIMUM_AVAILABLE_SPACE_IN_GB` against `^[0-9]+$` before it is used, and stops with an error if it isn't a plain number. The check happens before `check_disk_space` is defined, so it stops the whole step, not just the subshell that `$(...)` creates.

The arithmetic line now reads `$((10#${MINIMUM_AVAILABLE_SPACE_IN_GB} * 1024 * 1024))`. The `10#` forces base 10, so a value with a leading zero such as `08` is not read as an invalid octal number. The default of 6 and any other whole number of GB behave as before. Decimal values like `5.5` are now rejected; they already failed in the original bash arithmetic, but now the error says why.

