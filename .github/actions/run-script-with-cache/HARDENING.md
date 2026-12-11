<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--run-script-with-cache/v20261211-003156

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--run-script-with-cache/v20261211-003156** was hardened automatically. 3 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml references an action by a mutable tag, not a full commit SHA: `uses: actions/cache@v3`.

Locations:

- `action.yml:39`

### script-injection (severity: high)

Rule (a): the 'Run script' step puts an expression straight into the run: script: `if [[ ${{ inputs.is_windows }} == 'disabled' ]]; then`. Pass it through an env var (e.g. IS_WINDOWS: ${{ inputs.is_windows }}) and use "$IS_WINDOWS" in double quotes. Rule (b): the same step expands the workflow-controlled env var SCRIPT (from inputs.script) without quotes: `if [[ ! -f ${SCRIPT} ]]`, `if [[ ${SCRIPT} == *.bat ]]`, `${CONDA_RUN} ${SCRIPT}` and `${CONDA_RUN} bash ${SCRIPT}`. Quote it as "${SCRIPT}".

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

Pinned actions/cache@v3 to its full commit SHA, 6f8efc29b200d32929f49075959781ed54ec270c, looked up rather than guessed. Moved inputs.is_windows into an env var named IS_WINDOWS and wrote it as "$IS_WINDOWS" in the test. Put double quotes around every use of ${SCRIPT}. I left ${CONDA_RUN} unquoted, as upstream had it, because it's a command prefix that the shell needs to split into words. It also isn't set from an input. Nothing has been run or tested, and no re-analysis pass has been done yet.

### Iteration 2

**Fixes applied:** script-injection

**Notes:**

In the 'Run script' step, CONDA_RUN is now split once into an array using an unquoted assignment, `conda_run=(${CONDA_RUN})`, with a shellcheck SC2206 directive. This splits and globs the value exactly as upstream's unquoted expansion did. The script then runs with `${conda_run[@]+"${conda_run[@]}"}` in front of it. That form expands to nothing when CONDA_RUN is empty, so it stays safe under `set -u` on older bash versions too. Nothing was run to test this.

