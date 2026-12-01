<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261112-155209

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261112-155209** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a), direct expression interpolation: the 'Gather the metadata' step puts the input expression `${{ inputs.venv }}` straight into its run: script, in `if [[ -n "${{ inputs.venv }}" ]]; then` and `source "${{ inputs.venv }}"`. Because the value is substituted into the script text before the shell runs, a value containing quotes or `$(...)` will run as shell commands. Fix: add `VENV: ${{ inputs.venv }}` to the step's env: block, then use `"$VENV"` in the script.

Locations:

- `action.yml:57`
- `action.yml:58`

### unpinned-uses (severity: high)

A composite step references an action by a branch name, which can change at any time, instead of a fixed commit: `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`. Fix: pin it to a full 40-character commit SHA.

Locations:

- `action.yml:38`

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

**Fixes applied:** script-injection, static-inline-injection, unpinned-uses

**Notes:**

I fixed all four findings in action.yml.

1. Script injection (`script-injection` and both `static-inline-injection` findings): the 'Gather the metadata' step no longer puts `${{ inputs.venv }}` straight into its shell script. I added `VENV: ${{ inputs.venv }}` to the step's env: block and changed the script to use `"${VENV}"` in both the `-n` check and the `source` line. The script runs under bash, so this syntax is correct.

2. Unpinned action (`unpinned-uses`): the step that used `pytorch/test-infra/.github/actions/get-workflow-job-id@main` now points at the fixed commit 6f7274a0eff04dd4f8ada574e4e144610cece2c8, with a trailing comment noting it was `main`. That is the upstream commit this version (v20261112-155209) was built from, and a SHA lookup returned the same commit. One thing to know: the step now runs that commit's copy of get-workflow-job-id, not whatever is currently on `main`.

I haven't run the action after these edits.

