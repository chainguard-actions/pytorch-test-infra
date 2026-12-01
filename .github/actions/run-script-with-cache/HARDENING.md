<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--run-script-with-cache/v20261201-041850

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--run-script-with-cache/v20261201-041850** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Line 39 uses a version tag instead of a full 40-character commit SHA: `uses: actions/cache@v3`.

Locations:

- `action.yml:39`

### script-injection (severity: high)

Rule (a): the 'Run script' step puts an expression directly inside its run: script: `if [[ ${{ inputs.is_windows }} == 'disabled' ]]; then`. Move inputs.is_windows into an env: variable and reference it in double quotes.

Locations:

- `action.yml:51`

### script-injection (severity: high)

Rule (b): the 'Run script' step expands workflow-controlled variables without double quotes. SCRIPT comes from inputs.script. CONDA_RUN is inherited from the calling workflow. The offending lines are: `if [[ ! -f ${SCRIPT} ]]; then` (line 56), `if [[ ${SCRIPT} == *.bat ]]; then` (line 60), `${CONDA_RUN} ${SCRIPT}` (line 61) and `${CONDA_RUN} bash ${SCRIPT}` (line 63). Quote them as "$SCRIPT" and "$CONDA_RUN".

Locations:

- `action.yml:56`
- `action.yml:60`
- `action.yml:61`
- `action.yml:63`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.is_windows }}" appears directly in run: block of step "Run script"; move to env: map

Locations:

- `action.yml:51`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection, static-inline-injection

**Notes:**

I pinned actions/cache@v3 to its full commit SHA 6f8efc29b200d32929f49075959781ed54ec270c, with a '# v3' comment so the tag stays readable. I moved inputs.is_windows into the step's env: as IS_WINDOWS and quoted it in the check. SCRIPT is now double-quoted everywhere it's used. I did not quote CONDA_RUN, even though the finding asks for it, because it holds a multi-word command (e.g. 'conda run -p <env>'). Quoting it would turn that into a single word and the command would fail. Instead I assign it unquoted to an array, which splits it exactly as upstream's unquoted ${CONDA_RUN} did, and expand the array quoted. The expansion is written so an empty CONDA_RUN still works under set -u on older bash. I haven't run the changed step.

