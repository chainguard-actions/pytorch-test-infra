<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261103-202628

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261103-202628** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has a composite step that points to a mutable branch instead of a full commit SHA: `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`. Fix: pin it to a 40-character commit SHA.

Locations:

- `action.yml:38`

### script-injection (severity: high)

Sub-rule (a): the 'Gather the metadata' step puts the expression `${{ inputs.venv }}` straight into its run: script, in `if [[ -n "${{ inputs.venv }}" ]]; then` and `source "${{ inputs.venv }}"`. The value is substituted into the script text before the shell runs, so a crafted venv input can inject shell commands. Fix: pass it through an env: variable (e.g. VENV: ${{ inputs.venv }}) and refer to it as "$VENV" in the script.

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

Both findings are fixed in action.yml. Nothing was run or tested.

- **unpinned-uses:** `pytorch/test-infra/.github/actions/get-workflow-job-id@main` is now pinned to `e9b5b0a4c36ebfde49dec880ae77705038009471 # main`. That is the commit this mirror version was built from, given as upstream_commit in the request. I did not use lookup_action_sha, so this is not the current tip of `main`. It pins the sub-action to the same commit as the action itself. I also did not separately confirm that the sub-action path exists at that commit.
- **script-injection / static-inline-injection:** `inputs.venv` is now passed through a new `VENV` entry in the step's env: block, and the script uses `"${VENV}"` in the `-n` check and in `source`. Behaviour is unchanged: the venv is only activated when the input is set.

