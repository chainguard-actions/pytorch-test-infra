<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261208-223425

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261208-223425** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): in the 'Gather the metadata' step, the expression ${{ inputs.venv }} is placed straight into the run: script: `if [[ -n "${{ inputs.venv }}" ]]; then` and `source "${{ inputs.venv }}"`. The value is substituted into the script text before the shell runs, so a crafted input can execute commands. Fix: pass inputs.venv in through an env: variable (e.g. VENV) and use it double-quoted ("$VENV").

Locations:

- `action.yml:57`
- `action.yml:58`

### unpinned-uses (severity: high)

Unpinned action reference: `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main` points at a branch, not a full 40-character commit SHA. Fix: pin it to a commit SHA.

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

Fixed all four findings in action.yml.

- Script injection: `inputs.venv` is now passed into the 'Gather the metadata' step through a `VENV` env entry. The script uses it double-quoted (`"${VENV}"`) in both the empty check and the `source` line, so the input is no longer pasted into the script text.
- Unpinned action: the `get-workflow-job-id` sub-action now points at upstream commit 007f711fb87430f98e598615af3e9c70580668a6 (with a `# main` comment) instead of the `main` branch. I didn't look this commit up with lookup_action_sha; I used the request's upstream_commit so the sub-action is pinned to the same commit this version was built from.

Nothing was tested after the edits.

