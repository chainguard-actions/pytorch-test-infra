<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--run-script-with-cache/v20261208-223425

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--run-script-with-cache/v20261208-223425** was hardened automatically. 3 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml references an action by mutable tag instead of a full 40-char commit SHA: `uses: actions/cache@v3`.

Locations:

- `action.yml:40`

### script-injection (severity: high)

Step 'Run script' violates sub-rule (a): expression interpolated directly into run script: `if [[ ${{ inputs.is_windows }} == 'disabled' ]]; then`. It also violates sub-rule (b): workflow-controlled env vars are expanded without double quotes: `if [[ ! -f ${SCRIPT} ]]; then`, `if [[ ${SCRIPT} == *.bat ]]; then`, `${CONDA_RUN} ${SCRIPT}`, `${CONDA_RUN} bash ${SCRIPT}`. SCRIPT comes from inputs.script. CONDA_RUN is inherited from the calling workflow's env. Fix: move inputs.is_windows into an env var and quote it, and quote "$SCRIPT".

Locations:

- `action.yml:52`
- `action.yml:57`
- `action.yml:61`
- `action.yml:62`
- `action.yml:64`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.is_windows }}" appears directly in run: block of step "Run script"; move to env: map

Locations:

- `action.yml:51`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection, static-inline-injection

**Notes:**

Pinned actions/cache to its full commit SHA, 6f8efc29b200d32929f49075959781ed54ec270c, with a '# v3' comment. Moved inputs.is_windows into the step's env: as IS_WINDOWS and quoted it in the check. Every use of $SCRIPT is now double-quoted. ${CONDA_RUN} is left unquoted on purpose. It is a command prefix such as 'conda run -p ...' that the shell has to split into separate words, and it is the caller's own environment, not an input. A shellcheck disable comment notes this on those lines. Nothing was run to test the changes.

### Iteration 2

**Fixes applied:** script-injection

**Notes:**

Fixed the script-injection finding in the 'Run script' step of action.yml. I haven't run the action to test this. CONDA_RUN is now split into an array once, with an unquoted assignment `conda_run=(${CONDA_RUN})`. That splits and globs exactly the way upstream's unquoted prefix did. Both command lines now call it as `${conda_run[@]+"${conda_run[@]}"}`, so the words stay separate and nothing extra is passed when CONDA_RUN is empty. I used that longer form rather than plain `"${conda_run[@]}"` because older bash (3.2, on macOS) errors on an empty array under `set -u`. Upstream behaviour is otherwise unchanged: errexit is still applied the same way, and `set -u` still fails the step if CONDA_RUN is unset.

