<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261203-022143

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261203-022143** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml references an action by a mutable branch ref instead of a full 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`.

Locations:

- `action.yml:38`

### script-injection (severity: high)

Rule (a): the 'Gather the metadata' step puts the expression ${{ inputs.venv }} straight into the run: script: `if [[ -n "${{ inputs.venv }}" ]]; then` and `source "${{ inputs.venv }}"`. Because the value is substituted into the script text before the shell runs, a crafted venv input can break out of the quotes and run arbitrary commands. Fix: pass it through env (e.g. VENV: ${{ inputs.venv }}) and use "$VENV" in the script.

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

Fixed both findings in hardened/action/action.yml.

- Pinning: the get-workflow-job-id action was referenced by the `main` branch. It is now pinned to commit aa0bad8d660e413f600e31dcd8d9db676e3e56cc, with `# main` kept as a comment. That commit is the upstream_commit this mirror was built from, not a SHA I looked up with lookup_action_sha. It's the same pytorch/test-infra commit as the rest of this action, so the sub-action matches the version you're shipping. It is not the current tip of main.
- Script injection: `inputs.venv` was pasted straight into the shell script in the 'Gather the metadata' step. It is now passed in through the step's env as `VENV`, and the script uses "${VENV}" in both the empty check and the `source` line. Behaviour is the same as before: an empty value still skips the source, and a set value is still sourced as one quoted path.

I haven't run the action or re-run the analysis.

