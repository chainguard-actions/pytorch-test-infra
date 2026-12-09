<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--run-script-with-cache/v20261208-194157

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--run-script-with-cache/v20261208-194157** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml uses a tag instead of a full 40-character commit SHA: `uses: actions/cache@v3`.

Locations:

- `action.yml:39`

### script-injection (severity: high)

Step 'Run script', rule (a): an expression is placed straight into the run script: `if [[ ${{ inputs.is_windows }} == 'disabled' ]]; then`. inputs.is_windows is substituted into the script before bash parses it, so a crafted input can inject shell code. Fix: pass it through an env var (e.g. IS_WINDOWS: ${{ inputs.is_windows }}) and use "$IS_WINDOWS". Rule (b): workflow-controlled env vars are expanded without quotes: `if [[ ! -f ${SCRIPT} ]]`, `if [[ ${SCRIPT} == *.bat ]]`, `${CONDA_RUN} ${SCRIPT}` and `${CONDA_RUN} bash ${SCRIPT}`. SCRIPT comes from inputs.script. CONDA_RUN is inherited from the calling workflow's environment. Quote these expansions ("${SCRIPT}").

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

Pinned actions/cache@v3 to 6f8efc29b200d32929f49075959781ed54ec270c. Moved inputs.is_windows into env (IS_WINDOWS) and quoted it. Quoted the ${SCRIPT} expansions. CONDA_RUN is a command prefix such as 'conda run -p <env>', so it is still split on whitespace the same way upstream's unquoted expansion split it, via an unquoted array assignment. The array is then expanded quoted, with a guard so an empty value under set -u still works on bash 3.2. An unset CONDA_RUN under set -u still fails, as it did upstream.

