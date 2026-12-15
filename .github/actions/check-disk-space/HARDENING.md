<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--check-disk-space/v20261215-021312

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--check-disk-space/v20261215-021312** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): the step 'Get disk space usage and throw an error for low disk space' expands the workflow-controlled env var MINIMUM_AVAILABLE_SPACE_IN_GB (set from inputs.minimum-available-space-in-gb) without quotes inside a bash arithmetic expansion: `MINIMUM_AVAILABLE_SPACE_IN_KB=$(($MINIMUM_AVAILABLE_SPACE_IN_GB * 1024 * 1024))`. Bash evaluates the expanded text as an arithmetic expression, and array subscripts inside it are evaluated too. So a value like `a[$(cmd)]` runs a command. Check that the input is a plain integer before using it (e.g. `[[ "$MINIMUM_AVAILABLE_SPACE_IN_GB" =~ ^[0-9]+$ ]] || exit 1`), and refer to the variable by name without the `$` inside the arithmetic.

Locations:

- `action.yml:29`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In action.yml, the step now checks that MINIMUM_AVAILABLE_SPACE_IN_GB matches ^[0-9]+$ at the top level, before the function is defined, and exits 1 if not. The arithmetic now refers to the variable by name with no `$`: $((MINIMUM_AVAILABLE_SPACE_IN_GB * 1024 * 1024)). Bash still evaluates a variable's value as an expression even when it is used by name, so the check is the real protection. Not tested by running the action.

