<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--check-disk-space/v20261215-213929

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--check-disk-space/v20261215-213929** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b), an unquoted expansion of untrusted data. MINIMUM_AVAILABLE_SPACE_IN_GB comes from inputs.minimum-available-space-in-gb and is expanded unquoted inside bash arithmetic: `MINIMUM_AVAILABLE_SPACE_IN_KB=$(($MINIMUM_AVAILABLE_SPACE_IN_GB * 1024 * 1024))`. Bash evaluates the expanded text as an arithmetic expression. A value such as `a[$(cmd)]` makes bash run the command substitution in an array subscript, so this allows command injection. Fix: check that the value is an integer first (e.g. `[[ "$MINIMUM_AVAILABLE_SPACE_IN_GB" =~ ^[0-9]+$ ]] || exit 1`), then use it.

Locations:

- `action.yml:29`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Fixed in action.yml. The step now checks MINIMUM_AVAILABLE_SPACE_IN_GB against ^[0-9]+$ before anything else runs, and exits 1 with an error message if it isn't a non-negative integer. In the KB calculation, the arithmetic now uses the bare variable name, $((MINIMUM_AVAILABLE_SPACE_IN_GB * 1024 * 1024)), instead of the unquoted $MINIMUM_AVAILABLE_SPACE_IN_GB expansion. Behaviour change: upstream quietly treated a non-numeric value such as 'abc' as 0, which made the check pass; it now fails the step instead. Values with leading zeros such as '08' still fail as invalid octal numbers, the same as upstream. Nothing was run or tested; this was a single-file edit.

