<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261112-155209

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261112-155209** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml points to an action by a branch name, not a full 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`. Pin it to a full commit SHA.

Locations:

- `action.yml:38`

### script-injection (severity: high)

Rule (a) is broken in the 'Gather the metadata' step: the `run:` script inserts `${{ inputs.venv }}` directly. Offending lines: `if [[ -n "${{ inputs.venv }}" ]]; then` and `source "${{ inputs.venv }}"`. The input text is pasted into the script before the shell runs, so a value containing a quote character can inject shell commands. Fix: add `VENV: ${{ inputs.venv }}` to the step's `env:` block and use `"$VENV"` in the script.

Locations:

- `action.yml:57`
- `action.yml:58`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.venv }}" appears directly in run: block of step "Gather the metadata"; move to env: map

Locations:

- `action.yml:57`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.venv }}" appears directly in run: block of step "Gather the metadata"; move to env: map

Locations:

- `action.yml:58`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection, static-inline-injection

**Notes:**

Pinned the pytorch/test-infra/.github/actions/get-workflow-job-id action to 6f7274a0eff04dd4f8ada574e4e144610cece2c8, the upstream commit this version was built from. A lookup confirmed that SHA exists. Moved inputs.venv into the env: block of the 'Gather the metadata' step as VENV, and the script now uses "${VENV}" in the check and in the source line. Nothing was run or tested.

