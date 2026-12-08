<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--run-script-with-cache/v20261208-132919

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--run-script-with-cache/v20261208-132919** was hardened automatically. 3 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Composite step uses a mutable tag instead of a full commit SHA: `uses: actions/cache@v3`.

Locations:

- `action.yml:40`

### script-injection (severity: high)

Step 'Run script' breaks rule (a) and rule (b). Rule (a): an expression is placed straight into the run script: `if [[ ${{ inputs.is_windows }} == 'disabled' ]]; then`. The inputs.is_windows value is substituted into the script before bash runs, so a crafted value can run arbitrary commands. Rule (b): the workflow-controlled env vars SCRIPT (from inputs.script) and the inherited CONDA_RUN are expanded without quotes in `if [[ ! -f ${SCRIPT} ]]`, `if [[ ${SCRIPT} == *.bat ]]`, `${CONDA_RUN} ${SCRIPT}` and `${CONDA_RUN} bash ${SCRIPT}`. Fix: pass inputs.is_windows through an env var and quote it, and use "$SCRIPT" everywhere.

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

I fixed all three findings in action.yml. Nothing was run, so these changes are untested.

- **unpinned-uses:** `actions/cache@v3` is now pinned to commit 6f8efc29b200d32929f49075959781ed54ec270c (looked up, not guessed), with `# v3` kept as a comment.
- **script-injection / static-inline-injection:** `inputs.is_windows` now goes through a new env var, IS_WINDOWS, and is quoted in the check. `$SCRIPT` is double-quoted everywhere it's used.

I did not quote `${CONDA_RUN}`, although the finding asked for it. It holds a command prefix like `conda run -p ...` that has to split into separate words. Quoting it would turn the whole prefix into one argument and break the call. I added shellcheck disable comments to mark this as deliberate. An unquoted variable here doesn't run anything inside it, so leaving it as is doesn't allow injection.

### Iteration 2

**Fixes applied:** script-injection

**Notes:**

In the 'Run script' step, the script no longer runs the bare unquoted ${CONDA_RUN} expansion as a command. It now splits CONDA_RUN into an array once (conda_run=(${CONDA_RUN}), with a shellcheck disable comment). This splits on whitespace and expands globs exactly as upstream's unquoted use did, and it still fails under set -u when CONDA_RUN is unset, just like upstream. Both branches then run ${conda_run[@]+"${conda_run[@]}"} "${SCRIPT}" (adding 'bash' before "${SCRIPT}" for non-.bat scripts). The ${...+...} wrapper keeps an empty array from erroring under set -u on bash 3.2. I haven't run the action after this change.

