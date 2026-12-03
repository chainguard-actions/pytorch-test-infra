<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261119-192116

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261119-192116** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Sub-rule (a): the expression ${{ inputs.venv }} is placed directly into the 'Gather the metadata' run: script, in `if [[ -n "${{ inputs.venv }}" ]]; then` and `source "${{ inputs.venv }}"`. The value is substituted into the script text before bash runs, so a crafted venv input can break out of the quotes and run arbitrary commands. Fix: add `VENV: ${{ inputs.venv }}` to the step's env: block and use "$VENV" in the script.

Locations:

- `action.yml:57`
- `action.yml:58`

### unpinned-uses (severity: high)

This composite step uses a branch ref instead of a full commit SHA: `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`. Pin it to a 40-character commit SHA.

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

- **Script injection (`script-injection` and both `static-inline-injection` findings):** the "Gather the metadata" step now gets the venv input through its `env:` block as `VENV: ${{ inputs.venv }}`. The script reads it as "${VENV}" in both the `if` check and the `source` line, so the value is no longer pasted into the script text.
- **Unpinned action (`unpinned-uses`):** `pytorch/test-infra/.github/actions/get-workflow-job-id@main` is now pinned to `7f4a746b35c7ac614b8dbfe3eb8a4e25fd23b3a4 # main`. I used that commit because it is the upstream commit this mirror was built from, not because it is the current tip of `main`, so the sub-action matches the rest of this release. `lookup_action_sha` confirmed the commit exists in pytorch/test-infra but did not check that the get-workflow-job-id directory is there at that commit.

Nothing was run or tested.

