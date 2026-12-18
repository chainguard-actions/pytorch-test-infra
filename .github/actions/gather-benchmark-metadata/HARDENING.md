<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261218-031306

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261218-031306** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a) violated in the 'Gather the metadata' step: the expression ${{ inputs.venv }} is placed directly inside the run: script, in `if [[ -n "${{ inputs.venv }}" ]]; then` and `source "${{ inputs.venv }}"`. The value is pasted into the script before the shell runs, so it can break out of the quotes and run commands. Fix: add VENV: ${{ inputs.venv }} to the step's env: block and use "$VENV" in the script.

Locations:

- `action.yml:58`
- `action.yml:59`

### unpinned-uses (severity: high)

A composite step uses a branch ref instead of a full commit SHA: `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`. Pin it to a 40-character commit SHA.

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

**Fixes applied:** script-injection, unpinned-uses, static-inline-injection

**Notes:**

Both findings are fixed in action.yml.

- **Unpinned action:** the step that used get-workflow-job-id@main now points at f069e0f4371ec93daa120bdf98fdfc22ace12317, with `# main` kept as a comment. This is the upstream commit this mirror version was built from, and I confirmed it exists in pytorch/test-infra with lookup_action_sha.
- **Script injection (also reported as static-inline-injection):** in the 'Gather the metadata' step, `inputs.venv` is now passed through a new `VENV` entry in the step's env: block. The script reads it as `"${VENV}"` in both the empty check and the `source` line, so the input's text is no longer pasted into the script before it runs.

The script still behaves as before: it activates the virtual environment only when `venv` is set, and stops on the first error as it did upstream. I haven't run the action to test these edits.

