<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261118-220128

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261118-220128** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml uses a branch ref instead of a full 40-character commit SHA: 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main'.

Locations:

- `action.yml:38`

### script-injection (severity: high)

Rule (a) violation in step 'Gather the metadata': the expression ${{ inputs.venv }} is placed directly inside the run: script, at 'if [[ -n "${{ inputs.venv }}" ]]; then' and 'source "${{ inputs.venv }}"'. Whoever calls the action can put shell metacharacters in this value and run commands. Fix: pass the value through an env var (e.g. VENV: ${{ inputs.venv }}) and use "$VENV" in the script.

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

I fixed all three findings in action.yml, but I didn't run the action after the changes.

- **unpinned-uses:** the reference to pytorch/test-infra/.github/actions/get-workflow-job-id was on the `main` branch. It is now pinned to bd1d492a2fc0fbc2310fe4ebc4c4250abdbbf25c, with `# main` kept as a comment. That SHA comes from the request (the upstream commit this version was built from), not from lookup_action_sha. So it is the same code as this release rather than whatever `main` points to today.
- **script-injection / static-inline-injection:** the `venv` input was pasted straight into the script of the 'Gather the metadata' step. It is now passed in through a `VENV` environment variable, and the script uses `"${VENV}"` in both the empty check and the `source` line.

The step still runs a Python script at `${GITHUB_ACTION_PATH}/../../scripts/...`, two levels above the action. I didn't check whether that folder exists in the published copy; if it doesn't, the step will fail.

