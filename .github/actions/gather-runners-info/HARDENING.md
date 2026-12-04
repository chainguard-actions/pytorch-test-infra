<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--gather-runners-info/v20261203-172100

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--gather-runners-info/v20261203-172100** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the step 'Gather the runners information' puts the expression `${{ inputs.venv }}` straight into the run: script, in `if [[ -n "${{ inputs.venv }}" ]]; then` and `source "${{ inputs.venv }}"`. The value is substituted into the script text before bash parses it, so a crafted venv input can break out of the quotes and run arbitrary commands. Fix: pass it through `env: VENV: ${{ inputs.venv }}` and use `"$VENV"` in the script.

Locations:

- `action.yml:73`
- `action.yml:74`

### github-env-injection (severity: high)

The step 'Get device type' writes `echo "DEVICE_TYPE=$DEVICE_TYPE" >> $GITHUB_ENV` without the `printf '%s' ... | tr -d '\n\r'` sanitization. DEVICE_TYPE comes from external tool output (nvidia-smi, rocminfo, hl-smi, lscpu), and the branch taken depends on the inherited DEVICE_NAME variable. If no branch matches, an inherited DEVICE_TYPE value from the caller is passed on unchanged. A newline in the value could inject extra environment variables. Fix: `safe=$(printf '%s' "$DEVICE_TYPE" | tr -d '\n\r')`, then write `"DEVICE_TYPE=$safe"` to "$GITHUB_ENV".

Locations:

- `action.yml:65`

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

I fixed all four findings in action.yml, which was the only file I changed.

- **script-injection / static-inline-injection** (lines 73–74, step 'Gather the runners information'): `${{ inputs.venv }}` now goes in through the step's `env:` as `VENV`, and the script reads it as `"$VENV"` in both the `-n` check and `source`.
- **github-env-injection** (step 'Get device type'): newlines and carriage returns are now stripped from `DEVICE_TYPE` with `printf '%s' | tr -d '\n\r'` before it is written to `"$GITHUB_ENV"`. I also put quotes around `$GITHUB_ENV`.

One behaviour is the same as upstream: if no device branch matches and `DEVICE_TYPE` was never set, the script still stops on `set -u` at that line.

Nothing was run or tested. Edits only, no re-scan.

