<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--check-disk-space/v20261218-182821

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--check-disk-space/v20261218-182821** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): the env var MINIMUM_AVAILABLE_SPACE_IN_GB comes from inputs.minimum-available-space-in-gb and is expanded without quotes inside a bash arithmetic expression: `MINIMUM_AVAILABLE_SPACE_IN_KB=$(($MINIMUM_AVAILABLE_SPACE_IN_GB * 1024 * 1024))`. Bash arithmetic evaluates the expanded text, and that includes array subscripts. A value such as `a[$(cmd)]` would make the shell run `cmd`. Fix: check that the value is an integer first, for example `[[ "$MINIMUM_AVAILABLE_SPACE_IN_GB" =~ ^[0-9]+$ ]] || exit 1`. Then reference it inside the arithmetic without the `$` prefix or with a validated, quoted value.

Locations:

- `action.yml:28`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

I fixed the script-injection finding in action.yml. The step now checks that MINIMUM_AVAILABLE_SPACE_IN_GB is a whole number (matching ^[0-9]+$) at the top level of the script, before the check function runs. Any other value, including one written to run a command through bash arithmetic, now fails the step with an error. The arithmetic only ever sees the checked digits, and the `10#` prefix stops a value with leading zeros (such as 08) being read as octal. The default (6) and other whole numbers behave as before. I only reviewed the change by reading it; I didn't run the action.

