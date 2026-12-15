<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--run-script-with-cache/v20261215-021312

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--run-script-with-cache/v20261215-021312** was hardened automatically. 3 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml uses a tag instead of a full 40-character commit SHA: `uses: actions/cache@v3`.

Locations:

- `action.yml:39`

### script-injection (severity: high)

In the 'Run script' step: (a) an expression is placed straight into the run script: `if [[ ${{ inputs.is_windows }} == 'disabled' ]]; then`. Move it into an env var (e.g. IS_WINDOWS: ${{ inputs.is_windows }}) and use "$IS_WINDOWS". (b) Shell expansions of workflow-controlled env vars are not quoted: `if [[ ! -f ${SCRIPT} ]]`, `if [[ ${SCRIPT} == *.bat ]]`, `${CONDA_RUN} ${SCRIPT}`, `${CONDA_RUN} bash ${SCRIPT}`. SCRIPT comes from inputs.script, and CONDA_RUN is inherited from the calling workflow. Quote "${SCRIPT}". Also note that CONDA_RUN, a command prefix inherited from the workflow, is split on whitespace without quotes.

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

All three findings are fixed in action.yml. Nothing was run to test the changes.

- Pinned actions/cache@v3 to its full commit SHA 6f8efc29b200d32929f49075959781ed54ec270c, keeping '# v3' as a comment.
- Moved inputs.is_windows out of the 'Run script' step's shell code and into its env: block as IS_WINDOWS. The check now reads "${IS_WINDOWS}" in quotes.
- Put double quotes around every use of ${SCRIPT}.
- Left ${CONDA_RUN} unquoted on purpose. It holds a command prefix (such as 'conda run -p ...') and has to split into separate words, as it did upstream. Splitting a variable this way doesn't run anything inside it, so it can't be used to inject commands. Quoting it would turn the whole prefix into one word and the command would fail. Upstream's behaviour with set -u when CONDA_RUN isn't set is also unchanged.

### Iteration 2

**Fixes applied:** script-injection

**Notes:**

In the 'Run script' step, CONDA_RUN is now copied into a bash array with an unquoted assignment (`conda_run=(${CONDA_RUN})`, with the shellcheck SC2086,SC2206 directive). This splits the value the same way upstream's unquoted expansion did. The commands now expand the array quoted, using the `${conda_run[@]+...}` form, so an empty CONDA_RUN under `set -u` doesn't break on older bash. Argument handling is unchanged from upstream. Nothing was run to test it.

