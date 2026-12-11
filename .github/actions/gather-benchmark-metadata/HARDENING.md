<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261211-003156

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261211-003156** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml references a composite action step by a mutable branch, not a 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`. Pin it to a full commit SHA.

Locations:

- `action.yml:38`

### script-injection (severity: high)

Rule (a) is violated in the 'Gather the metadata' step: the `${{ inputs.venv }}` expression is placed directly inside the run: script, in `if [[ -n "${{ inputs.venv }}" ]]; then` and `source "${{ inputs.venv }}"`. The value is pasted into the script before bash parses it, so a crafted input can break out of the quotes and run its own commands. Move it into env (e.g. VENV: ${{ inputs.venv }}) and use "$VENV" in the script.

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

I made two changes in action.yml:
- The step that calls pytorch/test-infra/.github/actions/get-workflow-job-id used to point at `main`. It now points at the upstream commit 713d1fc226cdde70c2a4bfaf3e30d6e465acd240, with a `# main` comment for readability. That's the same commit this mirror was built from, and I confirmed it exists upstream. It isn't today's tip of `main`.
- The 'Gather the metadata' step pasted `inputs.venv` straight into its script. The value now goes through the step's `env:` block as VENV, and the script reads it as "${VENV}".

The script behaves the same as before. Nothing has been run or tested yet.

