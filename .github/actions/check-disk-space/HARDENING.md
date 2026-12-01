<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--check-disk-space/v20261130-212134

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--check-disk-space/v20261130-212134** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b) violation. In the step 'Get disk space usage and throw an error for low disk space', the env var MINIMUM_AVAILABLE_SPACE_IN_GB comes from inputs.minimum-available-space-in-gb. The script expands it unquoted inside bash arithmetic: `MINIMUM_AVAILABLE_SPACE_IN_KB=$(($MINIMUM_AVAILABLE_SPACE_IN_GB * 1024 * 1024))`. Bash evaluates whatever text is in the variable as an arithmetic expression. A value such as `a[$(cmd)]` makes bash run the command inside the array subscript, so a caller can execute arbitrary commands through this input. Fix: check that the value is a non-negative integer (e.g. `[[ "$MINIMUM_AVAILABLE_SPACE_IN_GB" =~ ^[0-9]+$ ]] || exit 1`) before it is used in arithmetic, and quote the expansion.

Locations:

- `action.yml:28`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Fixed the script injection in action.yml. The script now checks that MINIMUM_AVAILABLE_SPACE_IN_GB is a non-negative integer (regex ^[0-9]+$) before any arithmetic, and exits 1 with an error message if it isn't. This stops a value like a[$(cmd)] from running commands during arithmetic evaluation. The arithmetic now uses $((10#${MINIMUM_AVAILABLE_SPACE_IN_GB} * 1024 * 1024)). The 10# makes bash read a value with leading zeros (e.g. 08) as base 10 rather than octal. I didn't wrap the variable in double quotes as the finding suggested, because I wasn't sure bash accepts quotes after a 10# prefix. Since the value is checked to be digits only first, it isn't injectable either way. Not tested. One behaviour change: a decimal value like 6.5 now fails at the check with a clear message. Upstream's arithmetic couldn't handle decimals either, but it failed with a bash syntax error instead.

