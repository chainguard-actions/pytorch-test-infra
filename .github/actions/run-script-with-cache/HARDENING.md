<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--run-script-with-cache/v20261219-021841

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--run-script-with-cache/v20261219-021841** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

The composite step uses a tag instead of a full 40-character commit SHA: `uses: actions/cache@v3`.

Locations:

- `action.yml:39`

### script-injection (severity: high)

The 'Run script' step breaks two rules. (a) An expression is put straight into the run script: `if [[ ${{ inputs.is_windows }} == 'disabled' ]]; then`. Pass inputs.is_windows through an env var and quote it instead. (b) Workflow-controlled env vars are expanded without quotes: `${CONDA_RUN} ${SCRIPT}` (line 61) and `${CONDA_RUN} bash ${SCRIPT}` (line 63). SCRIPT comes from inputs.script, and CONDA_RUN is inherited from the calling workflow. Unquoted, the shell splits these values on whitespace and expands globs. `${SCRIPT}` is also unquoted inside the `[[ ... ]]` tests on lines 56 and 60. Quote them as "$SCRIPT".

Locations:

- `action.yml:51`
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

I fixed all three findings in action.yml. I haven't run the action, so none of this is tested.

- **unpinned-uses:** `actions/cache@v3` is now pinned to its full commit SHA, `6f8efc29b200d32929f49075959781ed54ec270c`, with `# v3` kept as a comment.
- **script-injection / static-inline-injection:** `inputs.is_windows` no longer appears directly in the script. It is passed in as the `IS_WINDOWS` env var and compared as `"$IS_WINDOWS"`. `SCRIPT` is now double-quoted in both `[[ ]]` tests and in both commands that run it.
- **CONDA_RUN left unquoted on purpose:** it is a command prefix such as `conda run -p <env>`, and quoting it would make it one word, so the step would fail trying to run a program with that whole name. Instead it is split into a bash array the same way upstream's unquoted `${CONDA_RUN}` split it, then expanded as `${conda_run[@]+"${conda_run[@]}"}`. That form keeps an empty or unset `CONDA_RUN` from erroring under `set -u` on older bash. The splitting is not an injection risk because nothing in the value gets evaluated.

