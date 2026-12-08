<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--check-disk-space/v20261208-132919

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--check-disk-space/v20261208-132919** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b) violation: the workflow-controlled input inputs.minimum-available-space-in-gb is passed in through env MINIMUM_AVAILABLE_SPACE_IN_GB and then expanded without quotes inside bash arithmetic: `MINIMUM_AVAILABLE_SPACE_IN_KB=$(($MINIMUM_AVAILABLE_SPACE_IN_GB * 1024 * 1024))`. Bash arithmetic evaluates its operands, so a value like `a[$(cmd)]` runs the command inside it. Fix: check the value against a numeric-only pattern first (e.g. `[[ "$MINIMUM_AVAILABLE_SPACE_IN_GB" =~ ^[0-9]+$ ]] || exit 1`), then use it.

Locations:

- `action.yml:29`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

I fixed the script-injection finding in action.yml. The script now checks MINIMUM_AVAILABLE_SPACE_IN_GB against ^[0-9]+$ at the top level and stops the step with exit 1 if it fails. That check sits outside the check_disk_space function on purpose: the function runs inside $(...) with set +e, so an exit 1 placed inside it would not fail the step. The arithmetic now reads the value as base 10 (10#), so a leading zero like 08 isn't treated as octal and rejected. Nothing was run to test it. One behaviour change: upstream accepted any value bash arithmetic could evaluate, such as a decimal or a negative number, and those now fail. The default of 6 and other whole numbers work as before.

