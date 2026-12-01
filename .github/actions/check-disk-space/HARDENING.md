<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--check-disk-space/v20261130-221525

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--check-disk-space/v20261130-221525** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b) violation: the workflow-controlled env var MINIMUM_AVAILABLE_SPACE_IN_GB, set from ${{ inputs.minimum-available-space-in-gb }}, is expanded unquoted inside a bash arithmetic expansion: `MINIMUM_AVAILABLE_SPACE_IN_KB=$(($MINIMUM_AVAILABLE_SPACE_IN_GB * 1024 * 1024))`. Bash evaluates arithmetic expressions recursively, so a value like `a[$(cmd)]` runs the command inside it. Fix: check the value is an integer first (e.g. `[[ "$MINIMUM_AVAILABLE_SPACE_IN_GB" =~ ^[0-9]+$ ]] || exit 1`), then use the quoted variable.

Locations:

- `action.yml:29`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

I fixed the script-injection finding in action.yml. The step now checks MINIMUM_AVAILABLE_SPACE_IN_GB against ^[0-9]+$ before doing anything else, and exits with an error if it doesn't match. That stops recursive arithmetic evaluation, where an input like a[$(cmd)] would run cmd. The arithmetic line now uses $(( 10#${MINIMUM_AVAILABLE_SPACE_IN_GB} * 1024 * 1024 )). The 10# prefix means a value with leading zeros, such as 08, is read as a normal base-10 number instead of failing as octal. I haven't run the changed step. One difference from upstream: a non-integer input such as 6.5 now stops the step with an explicit error. Upstream would also have failed on it, but inside the arithmetic instead. Nothing else in the action was changed.

