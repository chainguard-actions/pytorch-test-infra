<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--run-script-with-cache/v20261203-172100

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--run-script-with-cache/v20261203-172100** was hardened automatically. 3 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml references an action by a mutable tag, not a commit SHA: `uses: actions/cache@v3`. Pin it to the full 40-character commit SHA.

Locations:

- `action.yml:39`

### script-injection (severity: high)

'Run script' step. Rule (a): an expression is placed straight into the run script: `if [[ ${{ inputs.is_windows }} == 'disabled' ]]; then`. Rule (b): the SCRIPT env var (from inputs.script) and the inherited CONDA_RUN var are expanded without quotes: `if [[ ! -f ${SCRIPT} ]]; then`, `if [[ ${SCRIPT} == *.bat ]]; then`, `${CONDA_RUN} ${SCRIPT}`, `${CONDA_RUN} bash ${SCRIPT}`. Fix: pass inputs.is_windows in through env and use "$IS_WINDOWS", and put double quotes around every expansion of SCRIPT.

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

Pinned actions/cache@v3 to its full commit SHA, 6f8efc29b200d32929f49075959781ed54ec270c, with a '# v3' comment. inputs.is_windows now reaches the script through an IS_WINDOWS env var, and the script uses "$IS_WINDOWS" instead of the inline expression. Added double quotes around every SCRIPT expansion. I left CONDA_RUN unquoted on purpose: it holds a command prefix made of several words, such as 'conda run -p ...', and it comes from BUILD_ENV_FILE, not from a workflow expression. If it were quoted, the shell would treat the whole prefix as a single command name and the step would fail. Unquoted, it only word-splits; nothing inside it gets run as code. I added shellcheck disable comments on those two lines to say this is deliberate.

### Iteration 2

**Fixes applied:** script-injection

**Notes:**

In the 'Run script' step, CONDA_RUN is no longer expanded unquoted as the command. It is first assigned to an array the way upstream split it (conda_cmd=(${CONDA_RUN:-}), with a SC2086 directive), so it splits on whitespace and globs exactly as upstream's unquoted expansion did. The command then runs as ${conda_cmd[@]+"${conda_cmd[@]}"}, so an empty or unset CONDA_RUN still works under set -u on older bash versions. I did not use read -ra because it never globs, so it would split CONDA_RUN differently from upstream.

