<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-miniconda/v20261215-213929

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-miniconda/v20261215-213929** was hardened automatically. 7 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the 'Get date' step puts an input expression straight into the run script, unquoted: `echo "default_packages_checksum=$(echo -n ${{ inputs.default-packages }} | md5sum | awk '{print $1}' )" >> "${GITHUB_OUTPUT}"`. Shell metacharacters in the default-packages input run as commands. Fix: move it into env (e.g. DEFAULT_PACKAGES) and quote it: `printf '%s' "$DEFAULT_PACKAGES" | md5sum`.

Locations:

- `action.yml:43`

### script-injection (severity: high)

Rule (b): the 'Install miniconda' step expands ARCH unquoted in `case ${RUNNER_OS}-${ARCH} in`. ARCH comes from steps.arch.outputs.arch. Fix: quote it as `case "${RUNNER_OS}-${ARCH}" in`.

Locations:

- `action.yml:74`

### script-injection (severity: high)

The 'Setup conda environment with python' step breaks both rules. Rule (a): `${{ inputs.default-packages }} \` is placed directly in the conda create command. Rule (b): `${ENV_FILE_FLAG} \` is expanded unquoted, and its value comes from the environment-file input (ENV_FILE_FLAG="--file ${ENV_FILE}"). Fix: pass default-packages through env and split it into an array with a shellcheck directive. Build the env-file flag as an array, e.g. ENV_FILE_ARGS=(--file "$ENV_FILE"), and expand it as "${ENV_FILE_ARGS[@]}".

Locations:

- `action.yml:153`
- `action.yml:151`

### github-env-injection (severity: high)

The 'Update GitHub path to include miniconda install' step writes `echo "PATH=${MINICONDA_INSTALL_PATH}/bin:${PATH}"` to $GITHUB_ENV. PATH is inherited from the calling workflow and is not set in this script, and newlines are not stripped before the write. A newline in the inherited value would inject extra environment variables. Fix: sanitize first with `safe=$(printf '%s' "$PATH" | tr -d '\n\r')`.

Locations:

- `action.yml:104`

### unpinned-uses (severity: high)

Two composite steps reference actions by a mutable tag instead of a full commit SHA: `uses: actions/cache@v3` (Setup miniconda cache) and `uses: actions/cache@v3` (Setup miniconda env cache).

Locations:

- `action.yml:60`
- `action.yml:119`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.default-packages }}" appears directly in run: block of step "Get date"; move to env: map

Locations:

- `action.yml:43`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.default-packages }}" appears directly in run: block of step "Setup conda environment with python (v${{ inputs.python-version }})"; move to env: map

Locations:

- `action.yml:153`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection, github-env-injection, unpinned-uses, static-inline-injection

**Notes:**

All changes are in action.yml.
- Pinned both actions/cache@v3 steps to 6f8efc29b200d32929f49075959781ed54ec270c (# v3).
- 'Get date' step: default-packages now comes in through env as DEFAULT_PACKAGES. It is split with the quote-aware xargs method, because upstream pasted the expression straight into the script and the shell honoured quotes in it. The checksum is then taken over the tokens joined by single spaces, which is the same text upstream's 'echo -n' hashed, so cache keys stay the same.
- Quoted the case subject: "${RUNNER_OS}-${ARCH}".
- Newlines and carriage returns are now stripped from the PATH value before it is written to GITHUB_ENV.
- 'Setup conda environment' step: default-packages is passed through env and split the same quote-aware way into DEFAULT_PACKAGES_ARGS. The env-file flag is now built as an array, ENV_FILE_ARGS=(--file "$ENV_FILE"). Both arrays are expanded quoted in the conda create command.

### Iteration 2

**Fixes applied:** github-env-injection

**Notes:**

I fixed both github-env-injection findings in action.yml. Every value derived from RUNNER_TEMP, GITHUB_RUN_ID or CONDA_RUNTIME now has newlines stripped with printf '%s' | tr -d '\n\r' before it is written to $GITHUB_PATH or $GITHUB_ENV.

- 'Update GitHub path to include miniconda install': the miniconda bin path is stripped before it goes to $GITHUB_PATH, and $GITHUB_PATH is now double-quoted. The CONDA_EXE value written to $GITHUB_ENV is stripped too.
- 'Clone the base conda environment and update GitHub env': CONDA_PREFIX and CONDA_RUNTIME are each stripped once. The four writes (CONDA_ENV, CONDA_PREFIX, CONDA_RUN, CONDA_INSTALL) use the stripped values.

The written values are unchanged unless they contain a newline. Every edit captures a variable that is already set, so a failing command can't be hidden behind the strip step. I didn't run the action or a fresh analysis pass to confirm the findings are gone.

