<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--check-disk-space/v20261208-194157

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--check-disk-space/v20261208-194157** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b) violation: the env var MINIMUM_AVAILABLE_SPACE_IN_GB comes from inputs.minimum-available-space-in-gb and is expanded without quotes inside bash arithmetic: `MINIMUM_AVAILABLE_SPACE_IN_KB=$(($MINIMUM_AVAILABLE_SPACE_IN_GB * 1024 * 1024))`. Bash arithmetic evaluates its contents again. A value such as `a[$(cmd)]` runs a command through array-subscript evaluation. Check that the value is numeric first (e.g. `[[ "$MINIMUM_AVAILABLE_SPACE_IN_GB" =~ ^[0-9]+$ ]] || exit 1`), then use it as `$(( "$MINIMUM_AVAILABLE_SPACE_IN_GB" * 1024 * 1024 ))`.

Locations:

- `action.yml:29`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

I fixed the script-injection finding in action.yml. The step now checks that MINIMUM_AVAILABLE_SPACE_IN_GB is a whole number (^[0-9]+$) before anything else runs, and stops with an error if it isn't. The check sits outside check_disk_space because that function turns off stop-on-error (set +e). The arithmetic line now uses the quoted variable: $(( "$MINIMUM_AVAILABLE_SPACE_IN_GB" * 1024 * 1024 )). Nothing was tested or run. One behaviour change: a non-number or decimal value (such as 6.5) now fails at the start of the step with a clear message. Upstream would also have failed on that kind of value, just later, inside the calculation.

