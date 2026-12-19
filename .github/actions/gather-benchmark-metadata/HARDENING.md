<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261219-021841

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261219-021841** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the 'Gather the metadata' step puts the expression ${{ inputs.venv }} straight into the run: script, in `if [[ -n "${{ inputs.venv }}" ]]; then` and `source "${{ inputs.venv }}"`. The value is substituted into the script text before bash parses it, so an input containing a quote or $(...) can run arbitrary commands. Fix: pass it through env (VENV: ${{ inputs.venv }}) and use "$VENV" in the script.

Locations:

- `action.yml:57`
- `action.yml:58`

### unpinned-uses (severity: high)

This composite step's uses: ref points to a branch instead of a full commit SHA: `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`. Pin it to a 40-character commit SHA.

Locations:

- `action.yml:39`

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

1. **Script injection (three findings):** these were the same problem. The 'Gather the metadata' step pasted `${{ inputs.venv }}` straight into its script. I moved the value into the step's `env:` block as `VENV` and the script now reads it as "${VENV}".
2. **Unpinned uses:** the call to pytorch/test-infra/.github/actions/get-workflow-job-id was tracking the `main` branch. I pinned it to commit e49e3d24fdbb41217036a885c22f9519065dec5c with a `# main` comment. That is the upstream commit this version was built from (given in the request), so the sub-action matches the rest of the release. I didn't look up the current SHA of main, so the pin won't pick up anything that landed on main afterwards.

I haven't re-run the analysis or tested the action.

