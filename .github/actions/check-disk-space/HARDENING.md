<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--check-disk-space/v20261203-172100

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--check-disk-space/v20261203-172100** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): unquoted shell expansion of workflow-controlled data. The env var MINIMUM_AVAILABLE_SPACE_IN_GB comes from inputs.minimum-available-space-in-gb. It is expanded unquoted inside bash arithmetic: `MINIMUM_AVAILABLE_SPACE_IN_KB=$(($MINIMUM_AVAILABLE_SPACE_IN_GB * 1024 * 1024))`. Bash treats the expanded text as an arithmetic expression, so a value such as `a[$(cmd)]` would run commands. Fix: check that the value is a non-negative integer before using it, e.g. `[[ "$MINIMUM_AVAILABLE_SPACE_IN_GB" =~ ^[0-9]+$ ]] || { echo 'invalid input'; exit 1; }`. Quoting alone does not help inside $(( )).

Locations:

- `action.yml:28`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In action.yml, the step now checks that MINIMUM_AVAILABLE_SPACE_IN_GB is a non-negative integer (^[0-9]+$) as its first action. If the value fails the check, the step prints an error and exits 1. The check runs at the top of the script, not inside check_disk_space: that function runs inside $(...), where exit would only stop the subshell. The arithmetic now uses 10# so an input with a leading zero such as '08' is read as decimal instead of failing as a bad octal number. Valid inputs behave the same as before. Nothing has been run to test the change.

