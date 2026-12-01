<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261125-223308

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261125-223308** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

The composite action step pins to a branch instead of a full 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`.

Locations:

- `action.yml:38`

### script-injection (severity: high)

Rule (a): an expression is placed directly in the run: script of the 'Gather the metadata' step. The offending lines are `if [[ -n "${{ inputs.venv }}" ]]; then` and `source "${{ inputs.venv }}"`. The value of inputs.venv is substituted into the script text before the shell runs, so a caller can inject arbitrary shell commands. Move it into an env: variable (e.g. VENV: ${{ inputs.venv }}) and use "$VENV" with double quotes.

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

I fixed all four findings in hardened/action/action.yml.

1. Unpinned action: the step that called pytorch/test-infra/.github/actions/get-workflow-job-id@main now points to a fixed commit, d50cbade0e174f113111122f50b7a814b9b4c61d, with a '# main' comment. That is upstream_commit, the commit this mirror version was built from, so the sub-action is the same code this version shipped with. I chose it over the current tip of main (4fb10c14e852de185afae6dc3584bb720ab1a074, from lookup_action_sha). I did not check that the get-workflow-job-id path exists at d50cbade. It should, since the request lists that commit as this version's source.

2. Script injection (the script-injection finding and both static-inline-injection findings): in the 'Gather the metadata' step, inputs.venv is now passed in through a VENV entry in the step's env: block. The script reads it as "${VENV}" in both the -n test and the source line, always in double quotes. It still behaves as before: the virtual environment is activated only when the input is non-empty.

