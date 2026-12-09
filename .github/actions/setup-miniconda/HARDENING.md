<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-miniconda/v20261208-223425

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-miniconda/v20261208-223425** was hardened automatically. 7 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the 'Get date' step puts an input expression straight into the run script: `echo "default_packages_checksum=$(echo -n ${{ inputs.default-packages }} | md5sum | awk '{print $1}' )" >> "${GITHUB_OUTPUT}"`. Shell metacharacters in the input would run as commands. Move the input into an env: variable and quote it when it is used.

Locations:

- `action.yml:43`

### script-injection (severity: high)

Rule (b): the 'Install miniconda' step expands step-output data unquoted in a case statement: `case ${RUNNER_OS}-${ARCH} in`. ARCH comes from steps.arch.outputs.arch. Quote it: `case "${RUNNER_OS}-${ARCH}" in`.

Locations:

- `action.yml:74`

### script-injection (severity: high)

Rules (a) and (b): the 'Setup conda environment with python' step puts `${{ inputs.default-packages }}` straight into the run script, in the `conda create` command. It also expands `${ENV_FILE_FLAG}` unquoted, and that variable is built from the ENV_FILE input (`ENV_FILE_FLAG="--file ${ENV_FILE}"`). Route default-packages through env:. Pass the file flag as quoted separate arguments, for example by building an array: `--file "$ENV_FILE"`.

Locations:

- `action.yml:153`
- `action.yml:151`

### github-env-injection (severity: high)

The 'Update GitHub path to include miniconda install' step writes the inherited PATH variable to $GITHUB_ENV without sanitizing it: `echo "PATH=${MINICONDA_INSTALL_PATH}/bin:${PATH}"` inside `{ ... } >> "${GITHUB_ENV}"`. In a composite action, PATH is set by the calling workflow and is not computed in this script. A value containing newlines could inject extra environment variables. Strip newlines first with `printf '%s' ... | tr -d '\n\r'` before writing.

Locations:

- `action.yml:104`

### unpinned-uses (severity: high)

The composite steps refer to actions by a mutable tag instead of a full commit SHA: `uses: actions/cache@v3` (Setup miniconda cache) and `uses: actions/cache@v3` (Setup miniconda env cache). Pin both to a 40-character commit SHA.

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

I fixed every finding in action.yml. This was checked by reading the file only; nothing was run.

- **default-packages input:** it now comes in through an env var instead of sitting in the script text, in both the 'Get date' and 'Setup conda environment' steps. The value is split with the quote-aware xargs method, which splits it the same way upstream's script did. This includes a check that stops the step if the value has an unmatched quote. In 'Get date', the checksum is worked out with `echo -n` over the split list, so it should match upstream's for ordinary package lists and existing cache keys should still hit.
- **ENV_FILE_FLAG:** it is now a bash array, `--file "$ENV_FILE"`, so the file path is passed as its own quoted argument.
- **CONDA_EXTRA_FLAGS:** I removed this variable. It was always empty, so the conda command is unchanged.
- **case statement:** I quoted `${RUNNER_OS}-${ARCH}`.
- **PATH written to GITHUB_ENV:** newlines are stripped with `printf | tr -d '\n\r'` before it is written. I also quoted `$GITHUB_PATH`.
- **actions/cache:** both uses are pinned to the v3 commit `6f8efc29b200d32929f49075959781ed54ec270c`.

