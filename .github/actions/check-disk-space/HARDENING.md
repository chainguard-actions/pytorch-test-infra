<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--check-disk-space/v20261217-001248

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--check-disk-space/v20261217-001248** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Sub-rule (b): the workflow-controlled env var MINIMUM_AVAILABLE_SPACE_IN_GB (set from inputs.minimum-available-space-in-gb) is expanded unquoted inside a bash arithmetic expansion: `MINIMUM_AVAILABLE_SPACE_IN_KB=$(($MINIMUM_AVAILABLE_SPACE_IN_GB * 1024 * 1024))`. Bash substitutes the value as text and then evaluates it as an arithmetic expression. A crafted value such as `a[$(cmd)]` makes bash run the command. Fix: check that the value is a plain integer first (e.g. `[[ "$MINIMUM_AVAILABLE_SPACE_IN_GB" =~ ^[0-9]+$ ]] || exit 1`), then use it as `$(( MINIMUM_AVAILABLE_SPACE_IN_GB * 1024 * 1024 ))` or quote it.

Locations:

- `action.yml:29`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In action.yml, the step now checks that MINIMUM_AVAILABLE_SPACE_IN_GB is a plain integer (^[0-9]+$) before the disk check function is defined. If it isn't, the step exits with an error. The check sits at the top level of the script, not inside check_disk_space: that function runs in a subshell via $(...), so an exit there would only end the subshell. The arithmetic line is now $(( 10#${MINIMUM_AVAILABLE_SPACE_IN_GB} * 1024 * 1024 )). Once the value is checked, nothing in it can be run as code. The 10# prefix makes bash read numbers with leading zeros (e.g. 08) as decimal, not octal. The default of 6 and every other plain integer gives the same result as before. A non-integer value such as 6.5 now fails the step. Before, it caused a bash arithmetic error inside the subshell. I didn't run the changed script.

