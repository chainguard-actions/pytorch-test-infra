<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261208-132919

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261208-132919** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a) is violated in the 'Gather the metadata' step. The run block puts the expression inputs.venv straight into the shell script: `if [[ -n "${{ inputs.venv }}" ]]; then` and `source "${{ inputs.venv }}"`. The runner substitutes the value before the shell parses it, so a crafted venv input can break out of the quotes and run arbitrary commands. Fix: move the value into an env var (e.g. VENV: ${{ inputs.venv }}) and reference it as "$VENV".

Locations:

- `action.yml:57`
- `action.yml:58`

### unpinned-uses (severity: high)

A composite step points at a branch instead of a full commit SHA: `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`. Fix: pin it to a 40-character commit SHA.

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

Moved inputs.venv into the 'Gather the metadata' step's env: block as VENV, and the script now uses "${VENV}". Pinned pytorch/test-infra/.github/actions/get-workflow-job-id to commit 485af213861f9c37024e9ce8e83b684943bbd0f1, with '# main' as a comment. That commit comes from the request's upstream_commit field, not from a lookup; it is the build this mirror version was made from. Pinning there keeps the sub-action in step with this release, where the current main tip (70bf554f…) might not be. Nothing was run or tested.

