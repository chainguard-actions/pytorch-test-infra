<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261103-202628

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261103-202628** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a) violated: in the 'Gather the metadata' step, the expression ${{ inputs.venv }} is placed directly inside the run: script. The offending lines are `if [[ -n "${{ inputs.venv }}" ]]; then` and `source "${{ inputs.venv }}"`. The value is substituted into the script text before the shell runs, so a crafted input (for example one containing `"; malicious_cmd; "`) can run arbitrary commands. Fix: map it in env (VENV: ${{ inputs.venv }}) and use "$VENV" in the script.

Locations:

- `action.yml:57`
- `action.yml:58`

### unpinned-uses (severity: high)

A composite step references an action by a mutable branch instead of a full commit SHA: `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`. Pin it to a 40-character commit SHA.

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

I fixed all four findings in action.yml.

- **Script injection (3 findings):** the 'Gather the metadata' step no longer puts `${{ inputs.venv }}` straight into its script. The value now goes through the step's `env:` as `VENV`, and the script reads it as `"${VENV}"` when checking it and when sourcing it.
- **Unpinned action:** the reference to `pytorch/test-infra/.github/actions/get-workflow-job-id`, which pointed at the `main` branch, is now pinned to `e9b5b0a4c36ebfde49dec880ae77705038009471 # main`. That SHA is the upstream commit given in the request, the one this mirror version was built from. I didn't use the lookup tool, which would only have returned whatever `main` points to now.

Nothing has been run or tested.

