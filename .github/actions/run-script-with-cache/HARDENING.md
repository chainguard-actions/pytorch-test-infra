<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--run-script-with-cache/v20261203-165915

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--run-script-with-cache/v20261203-165915** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

The composite step pins its action to a version tag, not a full 40-character commit SHA: `uses: actions/cache@v3`. Pin it to a commit SHA, e.g. actions/cache@<sha> # v3.

Locations:

- `action.yml:39`

### script-injection (severity: high)

The 'Run script' step breaks both rules. Rule (a): an expression is placed directly inside the run script: `if [[ ${{ inputs.is_windows }} == 'disabled' ]]; then`. Pass inputs.is_windows through an env var (e.g. IS_WINDOWS) and use "$IS_WINDOWS" instead. Rule (b): workflow-controlled env vars are expanded without double quotes. SCRIPT comes from inputs.script and appears unquoted in `if [[ ! -f ${SCRIPT} ]]`, `if [[ ${SCRIPT} == *.bat ]]`, `${CONDA_RUN} ${SCRIPT}` and `${CONDA_RUN} bash ${SCRIPT}`. CONDA_RUN is inherited from the calling workflow and is also expanded unquoted. Quote these as "${SCRIPT}".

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

I fixed all three findings in action.yml. I haven't run the action to test the changes.

- **Unpinned action:** `actions/cache@v3` is now pinned to its full commit SHA, `actions/cache@6f8efc29b200d32929f49075959781ed54ec270c # v3`. I got the SHA from a lookup, not by guessing.
- **Inline expression (script-injection and static-inline-injection):** `inputs.is_windows` is no longer written into the script. It now comes in through the step's `env:` as `IS_WINDOWS` and the script reads `"${IS_WINDOWS}"`.
- **Unquoted variables:** every use of `SCRIPT` is now in double quotes.
- **`CONDA_RUN`:** I did not wrap this in quotes. It holds a command prefix like `conda run -p <env>`, so quoting it would pass the whole thing as one argument and break the command. Instead it is split into an array, `conda_run=(${CONDA_RUN})`, which breaks it up exactly as the original did. The script then runs `${conda_run[@]+"${conda_run[@]}"}`. That form keeps each piece as a separate argument. It also avoids an 'unbound variable' error under `set -u` on older bash versions when the array is empty.

