<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261125-022556

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261125-022556** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a) violated: the expression ${{ inputs.venv }} is placed straight into the run: script of the 'Gather the metadata' step. The lines are `if [[ -n "${{ inputs.venv }}" ]]; then` and `source "${{ inputs.venv }}"`. The template is filled in before bash parses the script, so a crafted venv value can break out of the quotes and run commands. Fix: add VENV: ${{ inputs.venv }} under env: and use "$VENV" in the script.

Locations:

- `action.yml:57`
- `action.yml:58`

### unpinned-uses (severity: high)

The composite step uses a branch ref instead of a full commit SHA: `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`. Pin it to a 40-character commit SHA.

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

I fixed all four findings in action.yml. 1) Script injection (counted by two findings): the 'Gather the metadata' step pasted inputs.venv straight into its script. I added it to the step's env: block as VENV and the script now uses "${VENV}" in both places. 2) Unpinned action: the step using pytorch/test-infra/.github/actions/get-workflow-job-id pointed at the main branch. I pinned it to commit 13fc79c71b9a7c86a46d898782991a6418778f0b and kept '# main' as a comment. That SHA is the upstream_commit from the request, the same test-infra commit this action version was built from. I did not look up where main points today, so the step now runs the job-id action as it was at that commit rather than the latest main. Nothing was run or tested.

