<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--check-disk-space/v20261201-041850

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--check-disk-space/v20261201-041850** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): the env var MINIMUM_AVAILABLE_SPACE_IN_GB comes from inputs.minimum-available-space-in-gb, and it is expanded unquoted inside bash arithmetic: `MINIMUM_AVAILABLE_SPACE_IN_KB=$(($MINIMUM_AVAILABLE_SPACE_IN_GB * 1024 * 1024))`. Bash evaluates the expanded text as an arithmetic expression, so a value like `a[$(cmd)]` runs a command through the array subscript. Quoting alone does not fix this. Check that the value is numeric before using it, for example `[[ "$MINIMUM_AVAILABLE_SPACE_IN_GB" =~ ^[0-9]+$ ]] || exit 1`, then use `$(( MINIMUM_AVAILABLE_SPACE_IN_GB * 1024 * 1024 ))`.

Locations:

- `action.yml:29`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In action.yml, the step now checks MINIMUM_AVAILABLE_SPACE_IN_GB against ^[0-9]+$ before anything else runs, and exits with an error if the value is not a whole number. The check sits outside check_disk_space because that function runs inside $(...), where an exit would only end the subshell and the step would carry on. The arithmetic now reads $(( 10#$MINIMUM_AVAILABLE_SPACE_IN_GB * 1024 * 1024 )), which only ever sees digits. The 10# prefix is one small change from upstream: bash would otherwise read a value with a leading zero, such as 08, as octal and fail; now it is treated as decimal. The default of 6 and any other whole number work exactly as before. A decimal value like 6.5 is now rejected with a clear message; upstream also failed on it, just with a bash arithmetic error. I have not run the action to test this.

