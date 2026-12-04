<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261203-165915

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261203-165915** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml references an action by a mutable branch instead of a full commit SHA: `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`.

Locations:

- `action.yml:38`

### script-injection (severity: high)

Rule (a) is violated in the 'Gather the metadata' step. The `${{ inputs.venv }}` expression is placed straight into the run: script: `if [[ -n "${{ inputs.venv }}" ]]; then` and `source "${{ inputs.venv }}"`. The value is substituted into the script text before the shell runs, so a crafted input can inject commands. Fix: map it through env (e.g. VENV: ${{ inputs.venv }}) and use "$VENV" in the script.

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

I fixed all four findings in hardened/action/action.yml.

1. **Unpinned action:** `pytorch/test-infra/.github/actions/get-workflow-job-id@main` now points at `@1f92f44f372f0170f082bf2900eb1df454e89940 # main`. That is the upstream commit this version was built from, taken from the request, so the sub-action matches the snapshot. The current tip of `main` resolved to 7cb880161c16e50911ed858d6bc65bfc1a85b239, which I did not use.

2. **Script injection (covers both injection findings):** the 'Gather the metadata' step no longer pastes `inputs.venv` into the script text. It is now passed in through the step's `env:` block as `VENV`, and the script uses `"${VENV}"` in both the empty check and the `source` line. The script behaves the same as before.

Nothing has been run to test these changes.

