<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261109-192709

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261109-192709** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the input expression `${{ inputs.venv }}` is placed directly into the run: script of the 'Gather the metadata' step: `if [[ -n "${{ inputs.venv }}" ]]; then` and `source "${{ inputs.venv }}"`. The value is substituted into the script text before bash parses it, so a crafted value can break out of the quotes and run commands. Fix: add `VENV: ${{ inputs.venv }}` to the step's env: block and use `"$VENV"` in the script.

Locations:

- `action.yml:57`
- `action.yml:58`

### unpinned-uses (severity: high)

A composite step references an action by a mutable branch instead of a full commit SHA: `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`. Pin it to a 40-character commit SHA.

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

- **Script injection:** the 'Gather the metadata' step no longer pastes `inputs.venv` straight into its shell script. The value now goes into the step's env: block as `VENV`, and the script uses `"${VENV}"` in both the empty-check and the `source` line.
- **Unpinned `uses:`:** `pytorch/test-infra/.github/actions/get-workflow-job-id` was pinned to `0569df511711f70601c984fe3a93dac324afc9ce`, with `# main` kept as a comment. I took that SHA from the request's upstream_commit (the test-infra commit this version was built from) rather than looking up where `main` points today. The two may differ, so the nested action is pinned to the same commit as the rest of this action.

I haven't run the action or the analysis again to confirm the findings are gone.

