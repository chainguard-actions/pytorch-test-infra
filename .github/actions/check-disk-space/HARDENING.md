<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--check-disk-space/v20261203-022143

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--check-disk-space/v20261203-022143** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b) violation: in the composite step 'Get disk space usage and throw an error for low disk space', the env var MINIMUM_AVAILABLE_SPACE_IN_GB is set from ${{ inputs.minimum-available-space-in-gb }}, and the script expands it unquoted inside shell arithmetic: `MINIMUM_AVAILABLE_SPACE_IN_KB=$(($MINIMUM_AVAILABLE_SPACE_IN_GB * 1024 * 1024))`. Bash evaluates the expanded text as an arithmetic expression, and that evaluation runs array subscripts. A value such as `a[$(cmd)]` would therefore run commands. Fix: check that the value is numeric first (e.g. `[[ "$MINIMUM_AVAILABLE_SPACE_IN_GB" =~ ^[0-9]+$ ]] || exit 1`), then use it in the arithmetic.

Locations:

- `action.yml:29`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Added a check at the top of the step that exits with an error unless MINIMUM_AVAILABLE_SPACE_IN_GB matches ^[0-9]+$. It runs before the value reaches bash arithmetic, so a value like a[$(cmd)] can no longer run commands. The arithmetic now uses a 10# prefix, which makes bash read the number as base 10, so a leading zero (e.g. 08) isn't parsed as octal. The check sits outside the check_disk_space function because that function runs in a subshell, where exit would not stop the step. Nothing was run to test this.

