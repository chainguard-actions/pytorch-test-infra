<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--check-disk-space/v20261219-021841

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--check-disk-space/v20261219-021841** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): the env var MINIMUM_AVAILABLE_SPACE_IN_GB comes straight from inputs.minimum-available-space-in-gb and is expanded unquoted inside a shell arithmetic expression: `MINIMUM_AVAILABLE_SPACE_IN_KB=$(($MINIMUM_AVAILABLE_SPACE_IN_GB * 1024 * 1024))`. Bash evaluates arithmetic recursively. A crafted value such as `a[$(cmd)]` runs a command when the array subscript is evaluated. Check first that the value is a plain integer (e.g. `[[ "$MINIMUM_AVAILABLE_SPACE_IN_GB" =~ ^[0-9]+$ ]] || exit 1`), then use it.

Locations:

- `action.yml:28`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

I fixed the script-injection finding in action.yml. The script now checks MINIMUM_AVAILABLE_SPACE_IN_GB before it runs anything else. If the value is not a plain non-negative integer (^[0-9]+$), it prints an error and the step fails, before any arithmetic happens. The arithmetic line now reads the value as base-10 (10#), so a value with a leading zero such as '08' is not taken as octal. The default of 6 works as before. One behaviour change: upstream's arithmetic expanded the value as an expression, so an input like '2+3' was accepted there and is now refused. Decimal values like 5.5 failed in upstream too. I didn't run the action after the edit.

