<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--gather-runners-info/v20261201-041850

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--gather-runners-info/v20261201-041850** was hardened automatically. 3 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the 'Gather the runners information' step puts the expression ${{ inputs.venv }} straight into the run: script: `if [[ -n "${{ inputs.venv }}" ]]; then` and `source "${{ inputs.venv }}"`. The value is substituted into the script before bash runs, so a crafted venv input can break out of the quotes and run arbitrary commands. Fix: add `env: VENV: ${{ inputs.venv }}` to the step and use "$VENV" in the script.

Locations:

- `action.yml:72`
- `action.yml:73`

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

**Fixes applied:** script-injection, static-inline-injection

**Notes:**

Moved ${{ inputs.venv }} into env VENV for the 'Gather the runners information' step and referenced "$VENV" in the bash script.

### Iteration 2

**Fixes applied:** github-env-injection

**Notes:**

Fixed the github-env-injection finding in the 'Get device type' step of action.yml. DEVICE_TYPE is now set to an empty string before the if-chain, so a value inherited from the calling workflow can't be written through. The value is also stripped of newlines and carriage returns before it goes to $GITHUB_ENV, using printf | tr -d '\n\r'. One behaviour change: if DEVICE_NAME matches none of the known values, DEVICE_TYPE is now written as an empty value instead of the inherited one. The previous step always sets DEVICE_NAME to one of the known values, so this should only matter if a caller sets DEVICE_NAME itself. I also quoted $GITHUB_ENV in both write lines. Nothing was tested.

