<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--check-disk-space/v20261130-235633

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--check-disk-space/v20261130-235633** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): the workflow-controlled env var MINIMUM_AVAILABLE_SPACE_IN_GB (set from inputs.minimum-available-space-in-gb) is expanded unquoted inside a bash arithmetic expansion: `MINIMUM_AVAILABLE_SPACE_IN_KB=$(($MINIMUM_AVAILABLE_SPACE_IN_GB * 1024 * 1024))`. Bash evaluates the value as an arithmetic expression, so a value like `a[$(cmd)]` runs the command inside it. Check that the value is a plain integer before using it, for example `[[ "$MINIMUM_AVAILABLE_SPACE_IN_GB" =~ ^[0-9]+$ ]] || exit 1`.

Locations:

- `action.yml:29`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

I fixed the high-severity script-injection finding in action.yml. The step now checks the minimum-available-space-in-gb input at the start and exits with an error if the value isn't a plain non-negative integer. This runs before the arithmetic expansion, so a value like a[$(cmd)] is rejected before bash can evaluate it. I also changed the arithmetic to $((10#${MINIMUM_AVAILABLE_SPACE_IN_GB:-0} * 1024 * 1024)). The 10# forces base-10, so a leading-zero value like 08 isn't read as octal and doesn't error. If the input is empty, it now falls back to 0. Upstream, an empty value made the arithmetic fail inside the check's subshell, and the step passed without printing a result. Now the step still passes but prints a Success line. Behaviour change: upstream, a non-integer value like 6.5 made the check silently pass the same way. It now fails the step with an error. I didn't run the action or any tests.

