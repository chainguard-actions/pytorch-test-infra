<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--run-script-with-cache/v20261201-180602

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--run-script-with-cache/v20261201-180602** was hardened automatically. 3 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml uses an action pinned to a mutable tag instead of a full 40-character commit SHA: `uses: actions/cache@v3`.

Locations:

- `action.yml:39`

### script-injection (severity: high)

Two problems in the 'Run script' step. (a) An expression is placed directly in the run script: `if [[ ${{ inputs.is_windows }} == 'disabled' ]]; then`. The input is substituted into the shell text before bash runs, so a crafted value can run arbitrary commands. Fix: pass it through env (e.g. IS_WINDOWS: ${{ inputs.is_windows }}) and use "$IS_WINDOWS" in the script. (b) The workflow-controlled env var SCRIPT (from inputs.script) is expanded without quotes: `if [[ ! -f ${SCRIPT} ]]; then`, `${CONDA_RUN} ${SCRIPT}` and `${CONDA_RUN} bash ${SCRIPT}`. These should be "${SCRIPT}".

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

Pinned actions/cache to its full commit SHA (6f8efc29b200d32929f49075959781ed54ec270c, with a # v3 comment). Moved inputs.is_windows into the step's env as IS_WINDOWS and referenced it quoted. Quoted every use of ${SCRIPT}, since it holds a single file path. Left ${CONDA_RUN} unquoted as upstream had it: it is a command prefix loaded from BUILD_ENV_FILE and needs to split into separate words.

### Iteration 2

**Fixes applied:** script-injection

**Notes:**

In the 'Run script' step, CONDA_RUN (set when the step sources BUILD_ENV_FILE) is now loaded into a bash array with an unquoted assignment: conda_run=(${CONDA_RUN}). It carries a shellcheck SC2206 disable. The script then runs as ${conda_run[@]+"${conda_run[@]}"} "${SCRIPT}" for .bat files and the same prefix plus bash "${SCRIPT}" otherwise. This splits and globs exactly as upstream's unquoted expansion did. The ${arr[@]+...} form is there because under set -u an empty array errors in older bash; with it, an empty CONDA_RUN adds no extra argument. If CONDA_RUN is unset, the step still stops under set -u, as upstream's did. Nothing was run or tested; this is a code edit only.

