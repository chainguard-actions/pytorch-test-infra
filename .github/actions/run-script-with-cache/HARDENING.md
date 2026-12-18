<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--run-script-with-cache/v20261215-213929

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--run-script-with-cache/v20261215-213929** was hardened automatically. 3 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml references an action by mutable tag rather than a 40-char commit SHA: `uses: actions/cache@v3`.

Locations:

- `action.yml:39`

### script-injection (severity: high)

Step 'Run script': (a) direct expression interpolation in run block: `if [[ ${{ inputs.is_windows }} == 'disabled' ]]; then` — inputs.is_windows should be passed via env and referenced as "$IS_WINDOWS". (b) unquoted expansion of workflow-controlled env var SCRIPT (from inputs.script): `if [[ ! -f ${SCRIPT} ]]`, `if [[ ${SCRIPT} == *.bat ]]`, `${CONDA_RUN} ${SCRIPT}`, `${CONDA_RUN} bash ${SCRIPT}` — must be double-quoted ("${SCRIPT}").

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

Pinned actions/cache to its full commit SHA 6f8efc29b200d32929f49075959781ed54ec270c, keeping '# v3' as a comment. In the 'Run script' step, moved inputs.is_windows into env as IS_WINDOWS so the run block now reads "${IS_WINDOWS}". Double-quoted every expansion of ${SCRIPT}, because it holds a single script path. Left ${CONDA_RUN} unquoted on purpose: it comes from the build environment file rather than from an input, and it can be a command with several words, so quoting it would break it. No tests were run.

### Iteration 2

**Fixes applied:** script-injection

**Notes:**

In the 'Run script' step, CONDA_RUN is now split into an array with an unquoted assignment, CONDA_RUN_ARR=(${CONDA_RUN}), marked with a shellcheck SC2206 directive. The array is then expanded quoted at both call sites. This splits and globs the value exactly the way upstream's unquoted ${CONDA_RUN} did, so the multi-word prefix still works. The expansion uses the ${arr[@]+...} form, so an empty CONDA_RUN adds no argument. It also avoids the unbound-variable error that bash 3.2 raises for an empty array under set -u. If CONDA_RUN is unset, set -u still fails the step as it did upstream. This change does not stop a workflow from setting CONDA_RUN to a command of its choice. That behaviour is what the action is built for and is unchanged.

