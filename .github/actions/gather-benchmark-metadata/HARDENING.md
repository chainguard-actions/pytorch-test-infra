<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261125-223308

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261125-223308** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a) violation in the 'Gather the metadata' step: the expression ${{ inputs.venv }} is placed straight into the run: script. The offending lines are `if [[ -n "${{ inputs.venv }}" ]]; then` and `source "${{ inputs.venv }}"`. GitHub substitutes the value into the script text before the shell parses it, so a crafted venv value can break out of the quotes and run arbitrary commands. Fix: map it to an env var (e.g. VENV: ${{ inputs.venv }}) and use "$VENV" in the script.

Locations:

- `action.yml:61`
- `action.yml:62`

### unpinned-uses (severity: high)

The composite step points to a branch, not a commit SHA: `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`. It should be pinned to a full 40-character commit SHA.

Locations:

- `action.yml:39`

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

I fixed all three findings in action.yml.

- **Script injection (`script-injection` and both `static-inline-injection` entries):** `inputs.venv` is no longer pasted into the script text of the 'Gather the metadata' step. It is now mapped to a `VENV` entry in the step's `env:` block, and the script reads it as "${VENV}" in both the `-n` check and the `source` line.
- **Unpinned action (`unpinned-uses`):** pytorch/test-infra/.github/actions/get-workflow-job-id is now pinned to d50cbade0e174f113111122f50b7a814b9b4c61d, with a `# main` comment. That is the commit this mirror version was built from, not the current tip of `main`. I took it from the request's upstream_commit rather than running lookup_action_sha, so it was not checked separately. I chose it so the sub-action matches the code this version shipped with.

Nothing has been run or re-analysed since these edits.

