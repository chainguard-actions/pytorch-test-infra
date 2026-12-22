<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--run-script-with-cache/v20261221-213042

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--run-script-with-cache/v20261221-213042** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Composite step uses a mutable tag instead of a full 40-character commit SHA: `uses: actions/cache@v3`.

Locations:

- `action.yml:39`

### script-injection (severity: high)

Step 'Run script' breaks rule (a): an expression is placed directly in the run script, `if [[ ${{ inputs.is_windows }} == 'disabled' ]]; then`. It also breaks rule (b): workflow-controlled env vars are expanded without double quotes. `SCRIPT` comes from inputs.script and appears as `if [[ ! -f ${SCRIPT} ]]`, `${CONDA_RUN} ${SCRIPT}` and `${CONDA_RUN} bash ${SCRIPT}`. `CONDA_RUN` is inherited from the calling workflow and is expanded unquoted as a command prefix. Fix: move inputs.is_windows into an env var and reference it as "$IS_WINDOWS". Double-quote "${SCRIPT}". If CONDA_RUN must expand to several words, turn it into an array, for example `# shellcheck disable=SC2206` followed by `CONDA_RUN_ARR=(${CONDA_RUN})`, then run it as `"${CONDA_RUN_ARR[@]}"`.

Locations:

- `action.yml:51`
- `action.yml:56`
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

I fixed all three findings in action.yml.

- **unpinned-uses:** actions/cache@v3 now points to the full commit SHA 6f8efc29b200d32929f49075959781ed54ec270c, with a `# v3` comment so the version stays readable.
- **script-injection and static-inline-injection:** inputs.is_windows no longer sits directly in the run script. It's passed through a new env variable, IS_WINDOWS, and the script reads it as "$IS_WINDOWS". SCRIPT is now double-quoted everywhere it's used.
- **CONDA_RUN:** this can be several words, so I put it into an array with an unquoted assignment. That splits and globs it exactly as upstream's unquoted use did. The command then runs through `${CONDA_RUN_ARR[@]+"${CONDA_RUN_ARR[@]}"}`. That form is there so an empty CONDA_RUN doesn't trip `set -u` on older bash versions.

