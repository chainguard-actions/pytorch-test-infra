<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--run-script-with-cache/v20261218-031306

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--run-script-with-cache/v20261218-031306** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml composite step uses a mutable tag rather than a full 40-character commit SHA: `uses: actions/cache@v3`.

Locations:

- `action.yml:39`

### script-injection (severity: high)

Step 'Run script': (a) An expression is put straight into the run script: `if [[ ${{ inputs.is_windows }} == 'disabled' ]]; then` (line 51). The input should go through an env var such as IS_WINDOWS and be used as "$IS_WINDOWS". (b) Workflow-controlled env vars are expanded without quotes: `if [[ ! -f ${SCRIPT} ]]` (line 56), `if [[ ${SCRIPT} == *.bat ]]` (line 60), `${CONDA_RUN} ${SCRIPT}` (line 61) and `${CONDA_RUN} bash ${SCRIPT}` (line 63). SCRIPT comes from inputs.script. CONDA_RUN is inherited from the calling workflow. Both should be double-quoted.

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

I pinned actions/cache@v3 to commit 6f8efc29b200d32929f49075959781ed54ec270c, with '# v3' kept as a comment. I moved inputs.is_windows into an IS_WINDOWS env var and quoted it in the if test. SCRIPT is now double-quoted everywhere it's used. CONDA_RUN is not wrapped in quotes: it holds a command prefix like 'conda run -p <env>', and quoting it would pass that as one word and break the call. Instead I split it into a bash array the same way upstream's unquoted expansion did, then call it with the empty-safe form ${arr[@]+"${arr[@]}"}. That form avoids an unbound-variable error under set -u on older bash (for example bash 3.2 on macOS). When CONDA_RUN is empty it behaves exactly as upstream did. Nothing has been run or tested.

