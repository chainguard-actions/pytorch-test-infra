<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--run-script-with-cache/v20261130-221525

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--run-script-with-cache/v20261130-221525** was hardened automatically. 3 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has a composite step that points to a mutable tag instead of a full 40-character commit SHA: `uses: actions/cache@v3`. Pin it to a commit SHA.

Locations:

- `action.yml:39`

### script-injection (severity: high)

Two violations in the 'Run script' step. Rule (a): an expression is placed directly in the run script: `if [[ ${{ inputs.is_windows }} == 'disabled' ]]; then`. Pass it through an env var and double-quote that var instead. Rule (b): the SCRIPT env var comes from inputs.script and is expanded without quotes: `if [[ ! -f ${SCRIPT} ]]`, `if [[ ${SCRIPT} == *.bat ]]`, `${CONDA_RUN} ${SCRIPT}` and `${CONDA_RUN} bash ${SCRIPT}`. Double-quote every one, e.g. "$SCRIPT".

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

Pinned actions/cache@v3 to its full commit SHA, 6f8efc29b200d32929f49075959781ed54ec270c, keeping '# v3' as a comment. In the 'Run script' step, inputs.is_windows is now passed in through a new IS_WINDOWS env var, and the run script reads it as "${IS_WINDOWS}". Every use of SCRIPT is now double-quoted: the file check, the .bat check and both script calls. SCRIPT holds a single path, so quoting it doesn't change how many arguments the commands get. I left ${CONDA_RUN} unquoted as upstream wrote it: it comes from the build env file, not from an input, and it may hold several words that need to split. The changes were not run or tested here.

### Iteration 2

**Fixes applied:** script-injection

**Notes:**

In the 'Run script' step, the unquoted ${CONDA_RUN} prefix now goes through an array (CONDA_RUN_ARR=(${CONDA_RUN}), with a shellcheck SC2206 disable comment), as the finding asked. The command is then called as ${CONDA_RUN_ARR[@]+"${CONDA_RUN_ARR[@]}"}. The array splits on whitespace and expands globs exactly as upstream's unquoted variable did, so commands run the same as before. The ${arr[@]+...} wrapper stops 'set -u' from failing when CONDA_RUN is empty on bash older than 4.4, which a plain "${arr[@]}" would do. One limit: CONDA_RUN is still a command prefix that comes from the sourced BUILD_ENV_FILE, so whoever controls that file still chooses what runs. That is how upstream designed it, and changing it would break the action. Nothing was run or tested; the change was only checked by reading the file.

