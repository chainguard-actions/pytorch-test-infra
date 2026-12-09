<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-miniconda/v20261208-194157

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-miniconda/v20261208-194157** was hardened automatically. 8 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the 'Get date' step puts an input expression straight into run: `echo "default_packages_checksum=$(echo -n ${{ inputs.default-packages }} | md5sum | awk '{print $1}' )" >> "${GITHUB_OUTPUT}"`. Whoever sets the input can run shell commands. Pass the value in through env: and quote it ("$DEFAULT_PACKAGES").

Locations:

- `action.yml:43`

### script-injection (severity: high)

Rule (a): the 'Setup conda environment with python' step puts `${{ inputs.default-packages }}` straight into the conda create command in run:. Rule (b) is also broken in this step: `${ENV_FILE_FLAG}` is expanded unquoted, and it holds the workflow-controlled input inputs.environment-file (ENV_FILE_FLAG="--file ${ENV_FILE}"). This is not a shellcheck-annotated array assignment, so the exemption does not apply.

Locations:

- `action.yml:153`
- `action.yml:151`

### script-injection (severity: high)

Rule (b): the 'Install miniconda' step expands workflow-controlled env vars without quotes: `case ${RUNNER_OS}-${ARCH} in`. ARCH comes from steps.arch.outputs.arch. Quote it as `case "${RUNNER_OS}-${ARCH}" in`.

Locations:

- `action.yml:74`

### unpinned-uses (severity: high)

Composite steps pin uses: to a mutable tag instead of a full commit SHA: `uses: actions/cache@v3` (Setup miniconda cache) and `uses: actions/cache@v3` (Setup miniconda env cache).

Locations:

- `action.yml:60`
- `action.yml:119`

### github-env-injection (severity: high)

The 'Update GitHub path to include miniconda install' step writes values built from inherited process env vars (RUNNER_TEMP, PATH) to $GITHUB_PATH and $GITHUB_ENV without the printf '%s' | tr -d '\n\r' sanitization: `echo "${MINICONDA_INSTALL_PATH}/bin" >> $GITHUB_PATH`, `echo "PATH=${MINICONDA_INSTALL_PATH}/bin:${PATH}"` and `echo "CONDA_EXE=..."` >> "${GITHUB_ENV}".

Locations:

- `action.yml:100`
- `action.yml:104`

### github-env-injection (severity: high)

The 'Clone the base conda environment and update GitHub env' step writes CONDA_PREFIX (built from the inherited RUNNER_TEMP/GITHUB_RUN_ID) and CONDA_RUNTIME (the output of `which conda`, which depends on the inherited PATH) to $GITHUB_ENV without the printf '%s' | tr -d '\n\r' sanitization: `echo "CONDA_ENV=${CONDA_PREFIX}"`, `echo "CONDA_PREFIX=${CONDA_PREFIX}"`, `echo "CONDA_RUN=${CONDA_RUNTIME} run -p ${CONDA_PREFIX} ..."` and `echo "CONDA_INSTALL=..."` >> "${GITHUB_ENV}".

Locations:

- `action.yml:200`
- `action.yml:202`
- `action.yml:203`
- `action.yml:204`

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

**Fixes applied:** script-injection, unpinned-uses, github-env-injection, static-inline-injection

**Notes:**

I fixed all the findings in action.yml; nothing has been run or tested yet.

- **Input pasted into scripts (script-injection, static-inline-injection):** `inputs.default-packages` was pasted straight into two scripts. It now arrives through `env:` as `DEFAULT_PACKAGES` in the 'Get date' step and the conda create step. Because it's a list of packages, it's split into a bash array the same quote-aware way the shell split it before, and that split fails if the value has an unmatched quote. The checksum is computed from the joined array, so it matches the old value for normal package lists.
- **Unquoted file flag:** `ENV_FILE_FLAG` is now an array, `(--file "$ENV_FILE")`, expanded as `"${ENV_FILE_FLAG[@]}"`, so the file path stays one argument.
- **Removed variable:** I dropped `CONDA_EXTRA_FLAGS`. It was always empty and expanded unquoted.
- **Unquoted case:** the platform check in the miniconda install step now reads `case "${RUNNER_OS}-${ARCH}"`.
- **Unpinned actions (unpinned-uses):** both `actions/cache@v3` uses are pinned to `6f8efc29b200d32929f49075959781ed54ec270c # v3`.
- **Writes to `$GITHUB_PATH` / `$GITHUB_ENV` (github-env-injection):** `RUNNER_TEMP`, `PATH`, `CONDA_PREFIX` and the `which conda` result now go through `printf '%s' | tr -d '\n\r'` first, and are written with `printf '%s\n'`. The `$GITHUB_PATH` target is now quoted.

