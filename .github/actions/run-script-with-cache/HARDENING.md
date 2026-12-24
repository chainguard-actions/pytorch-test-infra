<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--run-script-with-cache/v20261223-191820

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--run-script-with-cache/v20261223-191820** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml references an action by a mutable tag instead of a full 40-character commit SHA: `uses: actions/cache@v3`.

Locations:

- `action.yml:39`

### script-injection (severity: high)

Step 'Run script': (a) A GitHub expression is placed straight into the run script: `if [[ ${{ inputs.is_windows }} == 'disabled' ]]; then`. Pass inputs.is_windows through an env var and quote it. (b) Shell variables holding workflow-controlled data are expanded without quotes. SCRIPT comes from inputs.script, and CONDA_RUN is inherited from the calling workflow's env: `if [[ ! -f ${SCRIPT} ]]; then`, `if [[ ${SCRIPT} == *.bat ]]; then`, `${CONDA_RUN} ${SCRIPT}`, `${CONDA_RUN} bash ${SCRIPT}`.

Locations:

- `action.yml:51`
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

I fixed all three findings in action.yml. Nothing was run or tested.

- **Unpinned action:** `actions/cache@v3` is now pinned to its full commit SHA, `6f8efc29b200d32929f49075959781ed54ec270c`, with `# v3` kept as a comment.
- **Inline expression:** `inputs.is_windows` is no longer written directly into the script. It is passed in through a new `IS_WINDOWS` env entry and compared quoted.
- **Unquoted script path:** `SCRIPT` is now quoted wherever it is used, since it is a single file path.
- **`CONDA_RUN`:** this holds a command prefix such as `conda run -p ...`, so it has to be split into separate words, as upstream's unquoted use did. I split it into a bash array with `conda_run=(${CONDA_RUN})`, which splits it the same way upstream did. It is expanded as `${conda_run[@]+"${conda_run[@]}"}` so that an empty value doesn't trip `set -u` on older bash.

As before, if `CONDA_RUN` is unset and `is_windows` is `disabled`, `set -u` still stops the step.

