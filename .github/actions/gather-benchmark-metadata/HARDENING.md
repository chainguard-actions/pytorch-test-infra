<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261125-022556

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261125-022556** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml references an action by a mutable branch, not a 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`. Pin it to a full commit SHA.

Locations:

- `action.yml:38`

### script-injection (severity: high)

Rule (a), direct expression interpolation, in the 'Gather the metadata' step. The run block puts `${{ inputs.venv }}` straight into the shell script: `if [[ -n "${{ inputs.venv }}" ]]; then` and `source "${{ inputs.venv }}"`. The calling workflow controls this input, so a value containing quotes or other shell syntax can run arbitrary commands. Fix: pass it through an env var (e.g. `VENV: ${{ inputs.venv }}`) and use it double-quoted as "$VENV".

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

I fixed all four findings in `hardened/action/action.yml`.

- **Unpinned action:** `pytorch/test-infra/.github/actions/get-workflow-job-id@main` now points at commit 13fc79c71b9a7c86a46d898782991a6418778f0b (the `upstream_commit` this mirror was built from), with a `# main` comment. I took that commit from the request and didn't run `lookup_action_sha` on it.
- **Script injection (`script-injection` and both `static-inline-injection` findings):** in the 'Gather the metadata' step, `inputs.venv` now comes in through a `VENV` env entry. The script uses it as `"${VENV}"` in both the empty check and the `source` line.

Not changed, outside these findings: the step runs `python3 "${GITHUB_ACTION_PATH}/../../scripts/benchmarks/gather_metadata.py"`, but the action directory contains only `action.yml`. That script is two levels up, so it only exists if the mirror ships the rest of the test-infra repo with this action. Without it the step fails, so check this before publishing.

