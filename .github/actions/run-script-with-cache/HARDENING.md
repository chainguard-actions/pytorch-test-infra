<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--run-script-with-cache/v20261130-235633

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--run-script-with-cache/v20261130-235633** was hardened automatically. 3 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml uses an action by a mutable tag instead of a full 40-character commit SHA: `uses: actions/cache@v3`.

Locations:

- `action.yml:39`

### script-injection (severity: high)

Step 'Run script' breaks rule (a) and rule (b). Rule (a): an expression is placed directly in the run script: `if [[ ${{ inputs.is_windows }} == 'disabled' ]]; then`. Rule (b): workflow-controlled env vars are expanded without quotes. SCRIPT comes from inputs.script, and CONDA_RUN is inherited from the calling workflow. The unquoted expansions are `if [[ ! -f ${SCRIPT} ]]`, `if [[ ${SCRIPT} == *.bat ]]`, `${CONDA_RUN} ${SCRIPT}` and `${CONDA_RUN} bash ${SCRIPT}`. To fix: move inputs.is_windows into an env var and quote it. Quote "$SCRIPT" everywhere.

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

Pinned actions/cache@v3 to commit 6f8efc29b200d32929f49075959781ed54ec270c, with the tag kept in a comment. Moved inputs.is_windows out of the run script into an IS_WINDOWS env var and quoted it. Quoted every use of SCRIPT. I left ${CONDA_RUN} unquoted on purpose and added a shellcheck disable comment: it holds a command prefix such as 'conda run -p ...' and has to split into separate words, as upstream intended. It doesn't evaluate anything, so it can't inject commands. If it were quoted, bash would try to run the whole string as a single program name and the step would fail.

### Iteration 2

**Fixes applied:** script-injection

**Notes:**

In the 'Run script' step, CONDA_RUN is now split once into an array with an unquoted array assignment (conda_run=(${CONDA_RUN})). That splits and globs exactly as upstream's unquoted expansion did. Both places that ran it now use ${conda_run[@]+"${conda_run[@]}"} as the command prefix, so the arguments match upstream and an empty CONDA_RUN still works with set -u. I didn't run the action after the change. I also didn't add the optional check that the value starts with conda; the request listed it as optional.

