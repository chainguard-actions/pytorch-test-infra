<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261119-192116

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261119-192116** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the 'Gather the metadata' step puts an expression straight into its run: script: `if [[ -n "${{ inputs.venv }}" ]]; then` and `source "${{ inputs.venv }}"`. The value is substituted into the script before bash parses it, so a crafted venv input can run arbitrary commands. Fix: map it to an env var (VENV: ${{ inputs.venv }}) and use "$VENV" in the script.

Locations:

- `action.yml:57`
- `action.yml:58`

### unpinned-uses (severity: high)

A composite step references a branch instead of a full commit SHA: `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`.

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

I made two edits to action.yml.

1. The 'Gather the metadata' step no longer puts `${{ inputs.venv }}` straight into its script. I added `VENV: ${{ inputs.venv }}` to the step's env: block, and the script now reads `"${VENV}"` inside the `[[ -n ]]` test and the `source` line.

2. The `pytorch/test-infra/.github/actions/get-workflow-job-id@main` reference is now pinned to `7f4a746b35c7ac614b8dbfe3eb8a4e25fd23b3a4 # main`. That is the upstream_commit this mirror version was built from, and lookup_action_sha confirmed it exists in pytorch/test-infra. It is not the current tip of main, so the comment shows which branch the pin came from, not that the two match.

Nothing was run to test these changes.

