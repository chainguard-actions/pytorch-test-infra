<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261125-223308

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261125-223308** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

The composite step points at a branch, not a full 40-character commit SHA: 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main'. Anyone who can push to that branch can change the code this action runs.

Locations:

- `action.yml:38`

### script-injection (severity: high)

Rule (a): the 'Gather the metadata' step puts an expression straight into its run: script: 'if [[ -n "${{ inputs.venv }}" ]]; then' and 'source "${{ inputs.venv }}"'. The value is pasted into the script before bash runs, so a crafted venv input can inject shell commands. Fix: pass it through env (e.g. VENV: ${{ inputs.venv }}) and use "$VENV" in the script.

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

I fixed all four findings in action.yml.

- **Unpinned action:** `pytorch/test-infra/.github/actions/get-workflow-job-id` now points at commit d50cbade0e174f113111122f50b7a814b9b4c61d instead of the `main` branch. That is the upstream commit this mirror version was built from, so the sub-action matches the same release. I chose it over the current tip of `main` (3b16998ef915486854dae205fe08b9db5dbd2e54).
- **Script injection:** in the 'Gather the metadata' step, `inputs.venv` is now passed in through `env: VENV` and used as "${VENV}" in the script, so it is no longer pasted into the shell code. The `-n` check and the `source` call work the same as before.

I haven't run the action to test these changes.

