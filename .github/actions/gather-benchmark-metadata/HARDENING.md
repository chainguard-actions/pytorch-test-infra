<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261130-201607

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261130-201607** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the 'Gather the metadata' step puts the ${{ inputs.venv }} expression straight into the run: script: `if [[ -n "${{ inputs.venv }}" ]]; then` and `source "${{ inputs.venv }}"`. The value is substituted into the script text before bash parses it, so a crafted venv value can run arbitrary commands. Fix: pass it through env (VENV: ${{ inputs.venv }}) and use "$VENV" in the script.

Locations:

- `action.yml:57`
- `action.yml:58`

### unpinned-uses (severity: high)

A composite step points to a branch instead of a full commit SHA: `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`. Pin it to a 40-character commit SHA.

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

Both findings are fixed in action.yml.

- **Script and inline injection:** The 'Gather the metadata' step no longer puts `${{ inputs.venv }}` straight into its `run:` script. The value now goes through the step's `env:` block as `VENV`, and the script reads it as `"${VENV}"` in both the empty check and the `source` line.
- **Unpinned action:** `pytorch/test-infra/.github/actions/get-workflow-job-id` was pointing at `@main`. It is now pinned to commit `0f3cf1accec34250b7d4c3fa899fd5353335f782 # main`, which is the upstream commit this mirror version was built from. I chose that commit rather than the current tip of `main` so the sub-action matches the code this version shipped with. A lookup of that SHA against pytorch/test-infra returned the same 40-character commit. Nothing was run to test the action after these edits.

