<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--check-disk-space/v20261211-003156

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--check-disk-space/v20261211-003156** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): the env var MINIMUM_AVAILABLE_SPACE_IN_GB comes straight from inputs.minimum-available-space-in-gb, which the calling workflow controls. It is expanded unquoted inside a bash arithmetic context: `MINIMUM_AVAILABLE_SPACE_IN_KB=$(($MINIMUM_AVAILABLE_SPACE_IN_GB * 1024 * 1024))`. Bash re-evaluates the expanded text as an arithmetic expression, so a value like `a[$(cmd)]` runs a command through the array subscript. Fix: check the value before using it, for example `[[ "$MINIMUM_AVAILABLE_SPACE_IN_GB" =~ ^[0-9]+$ ]] || exit 1`. Then reference it inside the arithmetic without the `$`, or quote it.

Locations:

- `action.yml:29`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In action.yml, the step now checks MINIMUM_AVAILABLE_SPACE_IN_GB against ^[0-9]+$ before check_disk_space runs. The check happens in the main shell, so a bad value stops the step with an error. The arithmetic now names the variable without the '$', so bash no longer re-reads the input's text as an arithmetic expression. The default (6) and any whole number work the same as before. Not tested by running it.

