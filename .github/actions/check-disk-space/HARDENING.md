<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--check-disk-space/v20261203-165915

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--check-disk-space/v20261203-165915** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): the input-derived env var MINIMUM_AVAILABLE_SPACE_IN_GB (from inputs.minimum-available-space-in-gb) is expanded unquoted inside bash arithmetic: `MINIMUM_AVAILABLE_SPACE_IN_KB=$(($MINIMUM_AVAILABLE_SPACE_IN_GB * 1024 * 1024))`. Bash expands the variable first and then evaluates the result as an arithmetic expression. A value such as `a[$(cmd)]` makes bash run the command substitution inside the array subscript. Fix: check that the value is numeric first (e.g. `[[ "$MINIMUM_AVAILABLE_SPACE_IN_GB" =~ ^[0-9]+$ ]] || exit 1`), then use the quoted value in the calculation.

Locations:

- `action.yml:28`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

action.yml: the step now checks MINIMUM_AVAILABLE_SPACE_IN_GB against ^[0-9]+$ at the top of the script, outside the check_disk_space function, which runs in a subshell. If the value is not a whole number the step prints an error and exits 1. The calculation now uses the checked value as $(( 10#${MINIMUM_AVAILABLE_SPACE_IN_GB} * 1024 * 1024 )), so nothing in the input can be evaluated. The 10# prefix forces base 10, so a value with a leading zero such as 08 now counts as 8; upstream would have failed on it. Nothing else changed. I did not run the action.

