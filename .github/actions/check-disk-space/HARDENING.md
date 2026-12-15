<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--check-disk-space/v20261214-225716

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--check-disk-space/v20261214-225716** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): the workflow-controlled env var MINIMUM_AVAILABLE_SPACE_IN_GB (set from inputs.minimum-available-space-in-gb) is expanded unquoted inside bash arithmetic: `MINIMUM_AVAILABLE_SPACE_IN_KB=$(($MINIMUM_AVAILABLE_SPACE_IN_GB * 1024 * 1024))`. Bash evaluates the expanded text as an arithmetic expression, so an input like `a[$(cmd)]` makes the shell run the command substitution. Check that the value contains only digits first (e.g. `[[ "$MINIMUM_AVAILABLE_SPACE_IN_GB" =~ ^[0-9]+$ ]] || exit 1`) and use the quoted form.

Locations:

- `action.yml:28`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Fixed in action.yml. Before the arithmetic runs, the script now checks that MINIMUM_AVAILABLE_SPACE_IN_GB is digits only (^[0-9]+$) and stops the step with an error otherwise. The check sits at the top level, outside the function: the function runs inside $( ... ) with set +e, so an exit there would not stop the step. The arithmetic now reads $((10#${MINIMUM_AVAILABLE_SPACE_IN_GB} * 1024 * 1024)). Because only digits can reach it, nothing in the input can run as a command. The 10# prefix makes bash read the number as base 10, so a leading zero like 08 doesn't cause an octal error. Behaviour change: a non-numeric value used to count as 0 GB and pass, and now it fails the step. The default of 6 and any whole number still work as before. Nothing was run to test the change.

