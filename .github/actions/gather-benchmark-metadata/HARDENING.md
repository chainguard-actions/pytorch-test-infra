<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261109-192709

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261109-192709** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml pins a composite step to a branch, not a full commit SHA: `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`. Pin it to a 40-character commit SHA.

Locations:

- `action.yml:38`

### script-injection (severity: high)

Rule (a): the 'Gather the metadata' step puts `${{ inputs.venv }}` directly inside its run: script, in `if [[ -n "${{ inputs.venv }}" ]]; then` and `source "${{ inputs.venv }}"`. The value is inserted before the shell runs, so a crafted input can run commands. Pass it in through an env: variable (e.g. VENV: ${{ inputs.venv }}) and use "$VENV" with quotes in the script.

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

I fixed both findings in hardened/action/action.yml.

1. Unpinned action: the nested `pytorch/test-infra/.github/actions/get-workflow-job-id` step was pinned to the `main` branch. It is now pinned to commit 0569df511711f70601c984fe3a93dac324afc9ce, with `# main` kept as a comment. I took that SHA from the request's `upstream_commit` (the commit this version was built from) and didn't run `lookup_action_sha`, so it isn't today's tip of `main`. I didn't check that the sub-action exists at that commit.

2. Script injection: `inputs.venv` is now passed in through an env variable, `VENV`. The script uses `"${VENV}"` with quotes in both the `-n` check and the `source` line. It still sources the given path, as upstream did.

