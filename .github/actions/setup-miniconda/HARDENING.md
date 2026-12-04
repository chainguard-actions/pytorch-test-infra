<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-miniconda/v20261203-172100

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-miniconda/v20261203-172100** was hardened automatically. 8 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the 'Get date' step puts an expression straight into the run script: `echo "default_packages_checksum=$(echo -n ${{ inputs.default-packages }} | md5sum ...)" >> "${GITHUB_OUTPUT}"`. A caller-supplied value containing `$(...)`, `;` or backticks runs as shell code. Fix: pass the input through env (e.g. DEFAULT_PACKAGES) and use "$DEFAULT_PACKAGES" quoted.

Locations:

- `action.yml:41`

### script-injection (severity: high)

Rule (a): the 'Setup conda environment with python' step puts `${{ inputs.default-packages }}` straight into the run script as arguments to `conda create`. Rule (b) is also broken: `${ENV_FILE_FLAG}` (line 149) holds the value of ENV_FILE from inputs.environment-file and is expanded unquoted. It is a plain string expansion, not an array assignment with a shellcheck directive. Fix: route default-packages through env and turn both values into arrays that are expanded quoted.

Locations:

- `action.yml:151`
- `action.yml:149`

### script-injection (severity: high)

Rule (b): the 'Install miniconda' step expands workflow-controlled env vars unquoted in a case statement: `case ${RUNNER_OS}-${ARCH} in`. ARCH comes from steps.arch.outputs.arch. Fix: use `case "${RUNNER_OS}-${ARCH}" in`.

Locations:

- `action.yml:72`

### github-env-injection (severity: high)

Case (e): the 'Update GitHub path to include miniconda install' step writes inherited process env vars to $GITHUB_PATH and $GITHUB_ENV without first running them through `printf '%s' ... | tr -d '\n\r'`. These are RUNNER_TEMP (via MINICONDA_INSTALL_PATH) and PATH: `echo "${MINICONDA_INSTALL_PATH}/bin" >> $GITHUB_PATH` and `echo "PATH=${MINICONDA_INSTALL_PATH}/bin:${PATH}"` >> "${GITHUB_ENV}". $GITHUB_PATH is also unquoted.

Locations:

- `action.yml:98`
- `action.yml:102`

### github-env-injection (severity: high)

Case (e): the 'Clone the base conda environment and update GitHub env' step writes CONDA_PREFIX to $GITHUB_ENV without first running it through `printf '%s' ... | tr -d '\n\r'`. CONDA_PREFIX is built from the inherited env vars RUNNER_TEMP and GITHUB_RUN_ID. The writes are CONDA_ENV, CONDA_PREFIX, CONDA_RUN and CONDA_INSTALL; the last two also include the output of `which conda`, which depends on the inherited PATH.

Locations:

- `action.yml:200`

### unpinned-uses (severity: high)

action.yml has composite steps whose uses: refs are tags, not full commit SHAs: `uses: actions/cache@v3` (Setup miniconda cache) and `uses: actions/cache@v3` (Setup miniconda env cache).

Locations:

- `action.yml:58`
- `action.yml:117`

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

All fixes are in action.yml.
- default-packages is now passed through env as DEFAULT_PACKAGES in both the 'Get date' step and the 'Setup conda environment' step. It is split into an array with the quote-aware xargs method, because upstream pasted the expression straight into the script and the shell honored any quotes in it. In 'Get date', `echo -n "${pkgs[@]}"` produces the same checksum string as before. In the conda step the array is expanded quoted.
- ENV_FILE_FLAG and CONDA_EXTRA_FLAGS are now bash arrays, expanded as "${arr[@]}".
- The case statement now reads `case "${RUNNER_OS}-${ARCH}" in`.
- Values written to GITHUB_PATH and GITHUB_ENV (miniconda path, PATH, CONDA_PREFIX, the conda path from `which conda`) are captured first and then passed through `printf '%s' ... | tr -d '\n\r'`. $GITHUB_PATH is now quoted.
- Both actions/cache@v3 references are pinned to 6f8efc29b200d32929f49075959781ed54ec270c # v3.

