<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--gather-runners-info/v20261130-235633

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--gather-runners-info/v20261130-235633** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a) is violated: the 'Gather the runners information' step puts the expression ${{ inputs.venv }} straight into the run: script, on these two lines: `if [[ -n "${{ inputs.venv }}" ]]; then` and `source "${{ inputs.venv }}"`. The value is pasted into the script text before bash runs, so a crafted venv input (for example one containing `"; malicious; "`) can break out of the quotes and run its own commands. Fix: set env: VENV: ${{ inputs.venv }} on the step and use "$VENV" in the script.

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

In action.yml, the 'Gather the runners information' step no longer pastes ${{ inputs.venv }} straight into its script. The value now goes in through the step's env: block as VENV, and the script reads it as "$VENV". The if check and the source call work the same as before. Nothing has been run to test it.

