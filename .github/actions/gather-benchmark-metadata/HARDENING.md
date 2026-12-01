<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261130-235633

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261130-235633** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml refers to another action by a branch name, not a 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`. Whoever controls that branch can change the code this action runs. Pin it to a full commit SHA.

Locations:

- `action.yml:38`

### script-injection (severity: high)

Sub-rule (a), direct expression interpolation. The 'Gather the metadata' step puts the input expression `inputs.venv` straight into the run: script, in `if [[ -n "${{ inputs.venv }}" ]]; then` and `source "${{ inputs.venv }}"`. The value is pasted into the script text before the shell runs, so a crafted input can break out of the quotes and run its own commands. Pass it through an env: variable instead (e.g. VENV: ${{ inputs.venv }}) and refer to it as "$VENV" in the script.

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

Pinned pytorch/test-infra/.github/actions/get-workflow-job-id to bd5e508b2d5c4c38dceab9355b05946193abc108 (# main). That is the upstream commit this version was built from; lookup_action_sha confirmed it resolves, but I didn't check that the sub-action exists at that commit. Moved inputs.venv into the step's env as VENV and the script now uses "${VENV}" in the -n check and the source line. Nothing was run or tested after the edits.

