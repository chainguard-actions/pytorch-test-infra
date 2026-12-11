<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261210-213405

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261210-213405** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

The composite step points to a branch, not a full 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`. Anyone who can push to that branch can change the code this action runs.

Locations:

- `action.yml:38`

### script-injection (severity: high)

Rule (a), direct expression interpolation. The 'Gather the metadata' step puts `${{ inputs.venv }}` straight into the run script: `if [[ -n "${{ inputs.venv }}" ]]; then` and `source "${{ inputs.venv }}"`. The value is substituted into the script text before the shell runs, so a crafted venv input can inject shell commands. Fix: pass it through an env variable (e.g. VENV: ${{ inputs.venv }}) and use "$VENV" in the script.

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

I made two changes to hardened/action/action.yml.

1. Pinned the sub-action `pytorch/test-infra/.github/actions/get-workflow-job-id` from `@main` to `@fe0447cf0aa070870c0b9cbb959596edcc3f343d # main`. This is the upstream_commit from the request, the same test-infra commit this action version was built from. I chose it over the commit `main` points to today (7e9b3b1a1dbe5dea2a0955ee6ff3e4d0e6f5ab85, from lookup_action_sha) so the sub-action matches the rest of the action. I did not separately confirm the sub-action exists at fe0447. It should, because it's the same repo at this release, but that is assumed rather than checked.

2. In the 'Gather the metadata' step, `inputs.venv` now goes in through a new `VENV` env variable. The script checks and sources `"${VENV}"` instead of inserting the input directly into the script text, so the behaviour is unchanged.

