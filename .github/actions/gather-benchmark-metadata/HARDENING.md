<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261125-022556

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261125-022556** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the expression ${{ inputs.venv }} is placed directly inside the run: script of the 'Gather the metadata' step: `if [[ -n "${{ inputs.venv }}" ]]; then` and `source "${{ inputs.venv }}"`. The value is substituted into the script text before bash parses it, so the caller can inject shell commands. Fix: add `VENV: ${{ inputs.venv }}` to the step's env: block and refer to it as "$VENV" in the script.

Locations:

- `action.yml:57`
- `action.yml:58`

### unpinned-uses (severity: high)

The composite step refers to a branch, not a commit SHA: `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`. Pin it to a full 40-character commit SHA.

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

**Fixes applied:** script-injection, unpinned-uses, static-inline-injection

**Notes:**

Both findings are fixed in action.yml.

- **Script injection:** I added `VENV: ${{ inputs.venv }}` to the env: block of the 'Gather the metadata' step. The script now reads it as `"${VENV}"` in both the `-n` check and the `source` line, instead of having the expression pasted into the script text.
- **Unpinned uses:** `pytorch/test-infra/.github/actions/get-workflow-job-id@main` is now pinned to `13fc79c71b9a7c86a46d898782991a6418778f0b # main`. That is the upstream commit this version was built from, not the current tip of main. I confirmed with lookup_action_sha that it resolves to a real pytorch/test-infra commit, so the nested action matches the release being hardened.

One thing I noticed but didn't change: the step runs `${GITHUB_ACTION_PATH}/../../scripts/benchmarks/gather_metadata.py`, and the hardened action directory contains only action.yml. The script is probably only there in a full upstream repo checkout. This comes from upstream and isn't part of these findings.

