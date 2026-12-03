<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--run-script-with-cache/v20261203-022143

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--run-script-with-cache/v20261203-022143** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

A composite step pins an action to a version tag instead of a full 40-character commit SHA: `uses: actions/cache@v3`.

Locations:

- `action.yml:39`

### script-injection (severity: high)

The 'Run script' step breaks both sub-rules. (a) An expression is placed directly in the run script: `if [[ ${{ inputs.is_windows }} == 'disabled' ]]; then`. Fix: move it into an env var (e.g. IS_WINDOWS) and quote it as "$IS_WINDOWS". (b) Variables that come from the calling workflow are expanded without quotes. SCRIPT holds inputs.script, and CONDA_RUN is inherited from the caller. The lines are: `if [[ ! -f ${SCRIPT} ]]; then`, `if [[ ${SCRIPT} == *.bat ]]; then`, `${CONDA_RUN} ${SCRIPT}` and `${CONDA_RUN} bash ${SCRIPT}`. Fix: quote every expansion as "${SCRIPT}". CONDA_RUN is meant to hold several words, so to quote it, change it to an array or validate it.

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

I pinned actions/cache@v3 to its full commit SHA, 6f8efc29b200d32929f49075959781ed54ec270c, keeping '# v3' as a comment. In the 'Run script' step, inputs.is_windows now comes in through an env var, IS_WINDOWS, and is quoted where it's checked. Every ${SCRIPT} expansion is now double-quoted. CONDA_RUN is a command prefix of several words, so I split it into an array with an unquoted assignment, conda_run=(${CONDA_RUN:-}). That splits it on spaces exactly as upstream's unquoted ${CONDA_RUN} did. The commands then expand it as ${conda_run[@]+"${conda_run[@]}"}, which keeps each word a separate argument. That form also avoids an unbound-variable error under set -u on older bash when CONDA_RUN is empty. I haven't run the edited step.

