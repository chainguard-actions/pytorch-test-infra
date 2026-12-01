<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261125-223308

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261125-223308** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the 'Gather the metadata' step puts the expression ${{ inputs.venv }} straight into the run: script, in `if [[ -n "${{ inputs.venv }}" ]]; then` and `source "${{ inputs.venv }}"`. Expressions are substituted into the script text before bash parses it, so a caller-supplied value can break out of the quotes and run arbitrary commands. Fix: map the input through env (VENV: ${{ inputs.venv }}) and use "$VENV" in the script.

Locations:

- `action.yml:57`
- `action.yml:58`

### unpinned-uses (severity: high)

A composite step uses a mutable branch ref instead of a full commit SHA: `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`. The step also receives the github-token input.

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

I moved inputs.venv into the step's env: block as VENV. The script now checks and sources "${VENV}" instead of having the expression pasted into the run: text. I pinned get-workflow-job-id@main to the upstream commit this mirror was built from (d50cbade0e174f113111122f50b7a814b9b4c61d) and kept '# main' as a comment. I didn't confirm that SHA with lookup_action_sha, so it's taken from the request's upstream_commit. Current main is a different commit (4fb10c14e852de185afae6dc3584bb720ab1a074), so the pinned sub-action may be older than what @main used to pull in. Nothing was run to test the changes.

The metadata step runs ${GITHUB_ACTION_PATH}/../../scripts/benchmarks/gather_metadata.py, but this mirrored folder contains only action.yml. If the mirror doesn't include upstream's scripts/ directory at that relative path, the step will fail with a missing-file error. I didn't change this.

