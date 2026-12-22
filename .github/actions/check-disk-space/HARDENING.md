<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--check-disk-space/v20261221-213042

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--check-disk-space/v20261221-213042** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): the workflow-controlled env var MINIMUM_AVAILABLE_SPACE_IN_GB, set from inputs.minimum-available-space-in-gb, is expanded unquoted inside bash arithmetic: `MINIMUM_AVAILABLE_SPACE_IN_KB=$(($MINIMUM_AVAILABLE_SPACE_IN_GB * 1024 * 1024))`. Bash treats the variable's value as an arithmetic expression. A value such as `a[$(cmd)]` makes bash run the command inside it, so a caller can run commands this way. Adding quotes does not fix it, because the quoted text is still evaluated as arithmetic. Check that the value is a non-negative integer first (e.g. `[[ "$MINIMUM_AVAILABLE_SPACE_IN_GB" =~ ^[0-9]+$ ]] || exit 1`), then do the arithmetic.

Locations:

- `action.yml:29`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

I fixed the script-injection finding in action.yml. Nothing was run or tested.

- **Input check:** the script now confirms `MINIMUM_AVAILABLE_SPACE_IN_GB` is a non-negative integer (`^[0-9]+$`) before anything else. If it isn't, the step stops with an error. The check sits at the top of the script, not inside `check_disk_space`, because that function runs in a subshell via `$(...)`; an `exit` there would only end the subshell and the step would carry on.
- **Arithmetic:** it now reads `$((10#${MINIMUM_AVAILABLE_SPACE_IN_GB} * 1024 * 1024))`. The `10#` makes bash read the number as base 10, so a value with leading zeros like `08` is not taken as octal and rejected.

The default of 6 and any whole number still behave as before. A decimal value such as `6.5` used to fail inside bash's arithmetic and now fails at the new check with a clear error message.

