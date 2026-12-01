<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--run-script-with-cache/v20261130-201607

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--run-script-with-cache/v20261130-201607** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

The composite step points to a version tag, not a full 40-character commit SHA: `uses: actions/cache@v3`.

Locations:

- `action.yml:39`

### script-injection (severity: high)

The 'Run script' step breaks rule (a): an expression is placed directly into the run script: `if [[ ${{ inputs.is_windows }} == 'disabled' ]]; then`. It also breaks rule (b): workflow-controlled env vars are expanded without quotes. SCRIPT comes from inputs.script, and CONDA_RUN is inherited from the calling workflow. The unquoted lines are `if [[ ! -f ${SCRIPT} ]]`, `if [[ ${SCRIPT} == *.bat ]]`, `${CONDA_RUN} ${SCRIPT}` and `${CONDA_RUN} bash ${SCRIPT}`. Fix: pass inputs.is_windows through env and quote every expansion, for example "$SCRIPT".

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

Pinned actions/cache@v3 to 6f8efc29b200d32929f49075959781ed54ec270c. Moved inputs.is_windows into the IS_WINDOWS env var and quoted it in the comparison. Every use of SCRIPT is now quoted. CONDA_RUN is a command prefix such as 'conda run -p <env>', so it must still split into separate words. It now goes into an array with an unquoted assignment, which splits it on whitespace just as upstream's unquoted expansion did. The array is expanded so that an empty or unset CONDA_RUN still runs the script on its own, as before, and doesn't trip set -u on older bash. I haven't run the edited step.

