<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261119-192116

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261119-192116** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

The action points to another action by a branch name, not a commit SHA: `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`. Pin it to a full 40-character commit SHA.

Locations:

- `action.yml:38`

### script-injection (severity: high)

Rule (a): the 'Gather the metadata' step puts an `${{ inputs.venv }}` expression straight into the run: script, in `if [[ -n "${{ inputs.venv }}" ]]; then` and `source "${{ inputs.venv }}"`. GitHub substitutes the value before the shell runs, so a crafted input can inject commands. Pass it through env (e.g. `VENV: ${{ inputs.venv }}`) and use "$VENV" in the script.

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

I fixed both issues in action.yml. Nothing has been run or tested.

1. Pinned action: `pytorch/test-infra/.github/actions/get-workflow-job-id@main` now points to the full commit `7f4a746b35c7ac614b8dbfe3eb8a4e25fd23b3a4`, with `# main` kept as a comment. That commit is the upstream_commit given in the request, so the nested action matches the upstream commit this version was built from. Current `main` resolves to `415810dbc9fba1846c86594464a1afc36f361618` instead. I didn't use it because it's newer than this version.

2. Script injection: `inputs.venv` is now passed in through the step's `env:` block as `VENV`. The script checks and sources it as `"${VENV}"`, quoted, so a crafted value can no longer run commands. Nothing else in the step changed.

