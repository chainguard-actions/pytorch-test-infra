<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--check-disk-space/v20261223-191820

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--check-disk-space/v20261223-191820** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): the env var MINIMUM_AVAILABLE_SPACE_IN_GB comes straight from inputs.minimum-available-space-in-gb and is expanded unquoted inside a bash arithmetic expansion: `MINIMUM_AVAILABLE_SPACE_IN_KB=$(($MINIMUM_AVAILABLE_SPACE_IN_GB * 1024 * 1024))`. Bash pastes the raw text in and then evaluates it as arithmetic. A crafted value such as `a[$(cmd)]` makes bash run the command while it resolves the array subscript. Fix: check that the value is numeric first (e.g. `[[ "$MINIMUM_AVAILABLE_SPACE_IN_GB" =~ ^[0-9]+$ ]] || exit 1`) before using it in arithmetic.

Locations:

- `action.yml:28`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

I fixed the script-injection finding in action.yml. The script now checks MINIMUM_AVAILABLE_SPACE_IN_GB against ^[0-9]+$ as its first step and exits with an error if the value isn't a whole number. Only after that check does the value reach the arithmetic expansion, so it can no longer run commands. The arithmetic now reads the value as base-10 (10#), so a leading zero such as '08' isn't taken as an invalid octal number. I haven't run the action to test this. One behaviour change: any non-integer value now fails the step. That includes decimals like '6.5', which upstream also rejected, but only once the arithmetic ran.

