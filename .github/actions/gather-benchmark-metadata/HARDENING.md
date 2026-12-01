<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261125-223308

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261125-223308** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a) violation: the 'Gather the metadata' step puts the ${{ inputs.venv }} expression straight into the run: script: `if [[ -n "${{ inputs.venv }}" ]]; then` and `source "${{ inputs.venv }}"`. The expression is substituted into the script text before bash parses it, so a crafted venv value can run arbitrary commands. Fix: move it into an env: variable (e.g. VENV: ${{ inputs.venv }}) and use "$VENV" in the script.

Locations:

- `action.yml:58`
- `action.yml:59`

### unpinned-uses (severity: high)

A composite step references an action by a mutable branch instead of a full 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`.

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

1. Script injection (`script-injection` and both `static-inline-injection` findings): the 'Gather the metadata' step no longer puts `${{ inputs.venv }}` straight into its script. The value now goes in through a new `VENV` entry in the step's `env:` block, and the script uses `"${VENV}"` in both the `if` check and the `source` line.

2. Unpinned action (`unpinned-uses`): the step that called `pytorch/test-infra/.github/actions/get-workflow-job-id@main` now uses a full commit SHA, `d50cbade0e174f113111122f50b7a814b9b4c61d # main`. That's the upstream commit this version was built from, so the sub-action matches it. I picked it over the current tip of `main` (`c481dcb9154830f14c3fd13620326c3d3529bf82`), which is newer.

Nothing has been run or tested yet.

