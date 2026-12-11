<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--check-disk-space/v20261210-213405

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--check-disk-space/v20261210-213405** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b) violation, unquoted expansion of untrusted data. The env var MINIMUM_AVAILABLE_SPACE_IN_GB comes from inputs.minimum-available-space-in-gb, and it is expanded unquoted inside bash arithmetic expansion: `MINIMUM_AVAILABLE_SPACE_IN_KB=$(($MINIMUM_AVAILABLE_SPACE_IN_GB * 1024 * 1024))`. Bash evaluates the expanded value as an arithmetic expression. A value such as `a[$(cmd)]` runs command substitution, so a workflow-controlled input can execute commands. Fix: check that the value is a plain integer (e.g. `[[ "$MINIMUM_AVAILABLE_SPACE_IN_GB" =~ ^[0-9]+$ ]] || exit 1`) before the arithmetic, and quote the expansion.

Locations:

- `action.yml:28`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

In action.yml, the step now checks MINIMUM_AVAILABLE_SPACE_IN_GB against ^[0-9]+$ at the very top and exits with an error if it isn't a plain integer. The check sits outside check_disk_space because that function runs inside a $(...) subshell, so an exit there would only end the subshell and the step would keep going. The arithmetic expansion is now quoted: $(( "$MINIMUM_AVAILABLE_SPACE_IN_GB" * 1024 * 1024 )). Nothing was run to test this. One behaviour change: a decimal value like 6.5 now fails at the check with a clear error, where before it hit a bash arithmetic error. Integer values such as the default 6 behave as before.

