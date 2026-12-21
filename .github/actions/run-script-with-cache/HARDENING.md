<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--run-script-with-cache/v20261218-182821

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--run-script-with-cache/v20261218-182821** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml line 39 references a composite step by a mutable tag instead of a full 40-character commit SHA: `uses: actions/cache@v3`. Pin it to a commit SHA and keep the tag as a comment.

Locations:

- `action.yml:39`

### script-injection (severity: high)

Step 'Run script', rule (a): a GitHub expression is placed straight into the run: script. Line 51 reads `if [[ ${{ inputs.is_windows }} == 'disabled' ]]; then`. The input value is pasted into the bash source before the script runs, so a crafted value (e.g. `x ]]; malicious-cmd; [[ x`) runs as code. Fix: pass it through env (e.g. IS_WINDOWS: ${{ inputs.is_windows }}) and compare "$IS_WINDOWS".

Locations:

- `action.yml:51`

### script-injection (severity: high)

Step 'Run script', rule (b): workflow-controlled env vars are expanded without quotes. SCRIPT comes from inputs.script and is unquoted at line 56 `if [[ ! -f ${SCRIPT} ]]; then`, line 60 `if [[ ${SCRIPT} == *.bat ]]; then`, line 61 `${CONDA_RUN} ${SCRIPT}` and line 63 `${CONDA_RUN} bash ${SCRIPT}`. CONDA_RUN is inherited from the calling workflow and is also expanded unquoted as a command on lines 61 and 63. Quote "${SCRIPT}". For CONDA_RUN, either check it or build it as an array, because it is a multi-word command prefix.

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

I fixed all four findings in action.yml.

- **Unpinned `uses:`:** `actions/cache@v3` now points to the full commit SHA 6f8efc29b200d32929f49075959781ed54ec270c, with `# v3` kept as a comment.
- **Inline `is_windows` expression (two findings):** `inputs.is_windows` now goes through the step's `env:` as `IS_WINDOWS`, and the script compares the quoted `"$IS_WINDOWS"`.
- **Unquoted `SCRIPT`:** `SCRIPT` is now double-quoted at every use.
- **`CONDA_RUN`:** this is a command prefix made of several words, inherited from the calling workflow or the build env file. Instead of quoting it into one word, I split it into an array with the same unquoted expansion upstream used (`conda_run=(${CONDA_RUN})`), so it breaks into the same arguments as before. It runs as `${conda_run[@]+"${conda_run[@]}"}` so an empty value still works under `set -u`, including on older bash versions.

