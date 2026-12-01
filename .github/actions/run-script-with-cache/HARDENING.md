<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--run-script-with-cache/v20261130-212134

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--run-script-with-cache/v20261130-212134** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml composite step references a mutable tag instead of a full 40-char commit SHA: `uses: actions/cache@v3`.

Locations:

- `action.yml:39`

### script-injection (severity: high)

Rule (a): the 'Run script' step puts a GitHub expression directly into the run: script: `if [[ ${{ inputs.is_windows }} == 'disabled' ]]; then`. Fix: pass it through an env var (e.g. IS_WINDOWS: ${{ inputs.is_windows }}) and quote it as "$IS_WINDOWS".

Locations:

- `action.yml:51`

### script-injection (severity: high)

Rule (b): the same step expands workflow-controlled env vars without quotes. SCRIPT comes from inputs.script, and CONDA_RUN is inherited from the calling workflow. Offending lines: `if [[ ! -f ${SCRIPT} ]]; then`, `if [[ ${SCRIPT} == *.bat ]]; then`, `${CONDA_RUN} ${SCRIPT}`, `${CONDA_RUN} bash ${SCRIPT}`. Fix: quote them as "${SCRIPT}" (CONDA_RUN, if it is meant as a list of words, needs the hardened array form).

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

I pinned actions/cache to its full commit SHA, 6f8efc29b200d32929f49075959781ed54ec270c, keeping '# v3' as a comment. I moved inputs.is_windows into the step's env as IS_WINDOWS, and the script now compares the quoted "$IS_WINDOWS". Every use of SCRIPT is now quoted. CONDA_RUN is a command prefix made of several words, so it goes into a bash array assigned unquoted. That splits it the same way upstream's unquoted ${CONDA_RUN} did, and an empty value adds no argument. The array is expanded as ${arr[@]+"${arr[@]}"} so an empty CONDA_RUN does not trip set -u on older bash versions such as macOS bash 3.2. None of this has been run or tested.

