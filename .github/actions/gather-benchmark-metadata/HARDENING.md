<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261109-192709

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261109-192709** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml points to another action by a branch name instead of a commit SHA: `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`. A branch can change at any time, so pin it to a full 40-character commit SHA.

Locations:

- `action.yml:38`

### script-injection (severity: high)

Sub-rule (a): the 'Gather the metadata' step puts an `inputs.*` expression straight into its run: script: `if [[ -n "${{ inputs.venv }}" ]]; then` and `source "${{ inputs.venv }}"`. The value is substituted into the script before the shell runs it, so a crafted venv input can inject shell commands. Fix: set `VENV: ${{ inputs.venv }}` in the step's env: block and use "$VENV" in the script.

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

- **Unpinned action:** `pytorch/test-infra/.github/actions/get-workflow-job-id@main` is now pinned to commit 0569df511711f70601c984fe3a93dac324afc9ce, with a `# v20261109-192709` comment. I checked the SHA by looking up that tag in pytorch/test-infra, and it matches the upstream_commit in the request.
- **Script injection (one fix covers both related findings):** The 'Gather the metadata' step no longer puts `inputs.venv` directly into its script. The value now goes through `VENV` in the step's env: block, and the script reads it as "${VENV}" in both the empty-check and the `source` line. Behaviour is otherwise unchanged.

I didn't run the action after these changes.

