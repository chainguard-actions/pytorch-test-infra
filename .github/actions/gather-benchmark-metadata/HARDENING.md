<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261112-155209

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261112-155209** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml points a composite step at a branch instead of a full 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`. Anyone who can push to that branch can change the code this action runs.

Locations:

- `action.yml:38`

### script-injection (severity: high)

Sub-rule (a): the run: block of the 'Gather the metadata' step puts the `inputs.venv` expression straight into the shell script: `if [[ -n "${{ inputs.venv }}" ]]; then` and `source "${{ inputs.venv }}"`. The value is substituted into the script text before the shell runs, so a crafted value can break out of the quotes and run commands. Fix: pass it in through env (e.g. VENV: ${{ inputs.venv }}) and use "$VENV" in the script.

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

I made two fixes in `action.yml`.

1. **Unpinned action:** the `get-workflow-job-id` sub-action now points at the full SHA `6f7274a0eff04dd4f8ada574e4e144610cece2c8` with a `# v20261112-155209` comment, instead of `@main`. I took this SHA from the request's `upstream_commit`. I didn't look it up with `lookup_action_sha`, but it is the same upstream commit this action was built from, in the same repo.

2. **Script injection:** `inputs.venv` is now passed in through the step's `env:` block as `VENV`. The script reads it as `"${VENV}"` in both the `-n` check and the `source` line, so the value is no longer pasted into the script text. The script behaves the same as before.

Nothing was run to test these changes.

