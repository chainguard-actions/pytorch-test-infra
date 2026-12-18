<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--check-disk-space/v20261218-031306

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--check-disk-space/v20261218-031306** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b) violation: the input-derived env var MINIMUM_AVAILABLE_SPACE_IN_GB (from inputs.minimum-available-space-in-gb) is expanded unquoted inside bash arithmetic: `MINIMUM_AVAILABLE_SPACE_IN_KB=$(($MINIMUM_AVAILABLE_SPACE_IN_GB * 1024 * 1024))`. Bash evaluates the expanded text as an arithmetic expression. A value such as `a[$(cmd)]` makes bash run `cmd` while it evaluates the array subscript. Fix: before using the value, check that it is a plain integer, e.g. `[[ "$MINIMUM_AVAILABLE_SPACE_IN_GB" =~ ^[0-9]+$ ]] || exit 1`.

Locations:

- `action.yml:29`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In action.yml, the step now checks that MINIMUM_AVAILABLE_SPACE_IN_GB is a plain non-negative integer (^[0-9]+$) before anything reads it. If the check fails, the step prints an error and exits 1. This runs at the top of the script, outside the command substitution, so the failure stops the step. The arithmetic line now uses 10#${MINIMUM_AVAILABLE_SPACE_IN_GB}, so a value with leading zeros is read as decimal, not octal. Values with spaces around the number or a decimal point are now refused. Upstream accepted spaces and failed on decimals anyway. The default (6) works as before.

