<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--run-script-with-cache/v20261210-213405

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--run-script-with-cache/v20261210-213405** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has a composite step that refers to an action by a mutable tag instead of a full 40-character commit SHA: `uses: actions/cache@v3`.

Locations:

- `action.yml:39`

### script-injection (severity: high)

Rule (a) failed in the 'Run script' step. A GitHub Actions expression is placed directly inside the run: script: `if [[ ${{ inputs.is_windows }} == 'disabled' ]]; then`. The caller controls inputs.is_windows, and its value is substituted into the shell script before bash parses it. Fix: pass it through env (for example IS_WINDOWS: ${{ inputs.is_windows }}) and use "$IS_WINDOWS".

Locations:

- `action.yml:51`

### script-injection (severity: high)

Rule (b) failed in the 'Run script' step. Workflow-controlled env vars are expanded without quotes. SCRIPT comes from inputs.script, and CONDA_RUN is inherited from the calling workflow. Offending lines: `if [[ ! -f ${SCRIPT} ]]; then`, `if [[ ${SCRIPT} == *.bat ]]; then`, `${CONDA_RUN} ${SCRIPT}` and `${CONDA_RUN} bash ${SCRIPT}`. Fix: quote them, for example "${SCRIPT}".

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

Pinned actions/cache to 6f8efc29b200d32929f49075959781ed54ec270c (# v3). Moved inputs.is_windows into env IS_WINDOWS and quoted it. Quoted every ${SCRIPT} use. CONDA_RUN is a multi-word command prefix, so it is split into a bash array the same way upstream's unquoted expansion split it (conda_run=(${CONDA_RUN:-})). The array is expanded with ${arr[@]+...} so it still works under set -u on bash 3.2 when CONDA_RUN is empty.

