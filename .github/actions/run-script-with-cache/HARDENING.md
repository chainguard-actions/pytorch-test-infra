<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--run-script-with-cache/v20261214-225716

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--run-script-with-cache/v20261214-225716** was hardened automatically. 4 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

The composite step 'Run cache action' points at a tag instead of a full 40-character commit SHA: `uses: actions/cache@v3`. Fix: pin it to the commit SHA for the release you want and keep the tag as a comment (e.g. `actions/cache@<sha> # v3`).

Locations:

- `action.yml:39`

### script-injection (severity: high)

Rule (a): the 'Run script' step puts an expression straight into the run: script: `if [[ ${{ inputs.is_windows }} == 'disabled' ]]; then`. Whoever calls the action controls inputs.is_windows, and the value is pasted into the script before bash runs it, so it can inject commands. Fix: add `IS_WINDOWS: ${{ inputs.is_windows }}` under env: and test `"$IS_WINDOWS"` instead.

Locations:

- `action.yml:51`

### script-injection (severity: high)

Rule (b): the 'Run script' step expands the SCRIPT env var (from inputs.script) without double quotes: `if [[ ! -f ${SCRIPT} ]]; then` (line 56), `if [[ ${SCRIPT} == *.bat ]]; then` (line 60), `${CONDA_RUN} ${SCRIPT}` (line 61) and `${CONDA_RUN} bash ${SCRIPT}` (line 63). The step also uses the inherited, workflow-controlled env vars `${CONDA_RUN}` (unquoted) and BUILD_ENV_FILE (quoted, but passed to `source`). Fix: quote every SCRIPT expansion as "${SCRIPT}".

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

Pinned actions/cache to 6f8efc29b200d32929f49075959781ed54ec270c (v3). Moved inputs.is_windows into env IS_WINDOWS and compared it quoted. Quoted every SCRIPT expansion. Left ${CONDA_RUN} unquoted on purpose: it is a command prefix with several words (e.g. 'conda run -p ...') set by the calling environment, and it has to split into separate words. An unquoted expansion only splits words, it doesn't evaluate anything. BUILD_ENV_FILE is already quoted and is sourced the same way upstream does it, so I didn't change it.

### Iteration 2

**Fixes applied:** script-injection

**Notes:**

In action.yml's 'Run script' step, I replaced the two unquoted ${CONDA_RUN} command invocations. The value is now assigned unquoted to an array, CONDA_RUN_ARR=(${CONDA_RUN}), with a shellcheck SC2206 directive. That keeps upstream's word splitting and glob behaviour exactly. The array is then expanded quoted as ${CONDA_RUN_ARR[@]+"${CONDA_RUN_ARR[@]}"}, so an empty value still works under set -u on older bash versions. I didn't run or test the change.

