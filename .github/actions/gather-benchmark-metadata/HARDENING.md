<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261223-191820

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261223-191820** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml points to an action by a branch name instead of a full 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`. Whatever is pushed to that branch will run in this action. Pin it to a commit SHA.

Locations:

- `action.yml:38`

### script-injection (severity: high)

Rule (a), direct expression interpolation: the 'Gather the metadata' step puts `${{ inputs.venv }}` straight into the run: script, in `if [[ -n "${{ inputs.venv }}" ]]; then` and `source "${{ inputs.venv }}"`. The value is substituted into the script text before the shell runs, so a crafted venv input can inject shell commands. Move it into an env: variable (e.g. VENV: ${{ inputs.venv }}) and refer to it as "$VENV" with double quotes.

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

Pinned the nested action `pytorch/test-infra/.github/actions/get-workflow-job-id@main` to commit f2fdb6c091426b150006c620ec46df6d1c252e55 with a `# main` comment. I used the upstream commit given in the request, not wherever `main` points today, and checked with lookup_action_sha that it is a real commit in pytorch/test-infra. Fixed the script injection in the 'Gather the metadata' step: `inputs.venv` now goes into an env variable `VENV`, and the script reads it as "${VENV}" in both the empty check and the `source` line. Nothing was run to test the changes.

