<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--gather-runners-info/v20261208-223425

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--gather-runners-info/v20261208-223425** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Sub-rule (a): the 'Gather the runners information' step puts the expression ${{ inputs.venv }} straight into the run: script: `if [[ -n "${{ inputs.venv }}" ]]; then` and `source "${{ inputs.venv }}"`. The value is pasted into the script before bash parses it, so a crafted venv input can run arbitrary commands. Fix: pass it through env (VENV: ${{ inputs.venv }}) and use "$VENV" in the script.

Locations:

- `action.yml:79`
- `action.yml:80`

### github-env-injection (severity: high)

The 'Get device type' step runs `echo "DEVICE_TYPE=$DEVICE_TYPE" >> $GITHUB_ENV` without the newline-stripping step. If DEVICE_NAME (an inherited env var) matches none of the branches, DEVICE_TYPE is never set in the script, so whatever value the calling workflow gave it is written to GITHUB_ENV as-is. The hardware command output is not sanitized either. Fix: `safe=$(printf '%s' "${DEVICE_TYPE:-}" | tr -d '\n\r')` before the write, and quote "$GITHUB_ENV".

Locations:

- `action.yml:71`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.venv }}" appears directly in run: block of step "Gather the runners information"; move to env: map

Locations:

- `action.yml:73`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.venv }}" appears directly in run: block of step "Gather the runners information"; move to env: map

Locations:

- `action.yml:74`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection, static-inline-injection, github-env-injection

**Notes:**

Fixed all four findings in action.yml:
- script-injection / static-inline-injection: the 'Gather the runners information' step no longer pastes inputs.venv into the script. It now passes it through env (VENV) and uses "$VENV" in the if test and the source line.
- github-env-injection: the 'Get device type' step now strips newlines and carriage returns from DEVICE_TYPE before writing it, using printf '%s' "${DEVICE_TYPE:-}" | tr -d '\n\r'. $GITHUB_ENV is now quoted there and in the 'Get device name' step.

One behaviour change, done because the finding asked for this exact form: the script runs with set -u, so upstream stopped with an error when DEVICE_TYPE was never set. With ${DEVICE_TYPE:-} it now writes an empty value and carries on. If you'd rather keep upstream's hard failure, use "$DEVICE_TYPE" inside the printf instead. The newline stripping still works with either form.

Nothing was run or tested; these are edits to action.yml only.

