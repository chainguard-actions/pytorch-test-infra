<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-miniconda/v20261217-001248

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-miniconda/v20261217-001248** was hardened automatically. 8 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): in the 'Get date' step, an expression is placed straight into the run script: `echo "default_packages_checksum=$(echo -n ${{ inputs.default-packages }} | md5sum | awk '{print $1}' )" >> "${GITHUB_OUTPUT}"`. If the input contains $(...), backticks or ;, those commands run. Fix: pass the input through an env var and quote it, e.g. `printf '%s' "$DEFAULT_PACKAGES"`.

Locations:

- `action.yml:43`

### script-injection (severity: high)

Rule (b): in the 'Install miniconda' step, `case ${RUNNER_OS}-${ARCH} in` expands variables without quotes. ARCH comes from steps.arch.outputs.arch, which is workflow-controllable. Fix: `case "${RUNNER_OS}-${ARCH}" in`.

Locations:

- `action.yml:74`

### script-injection (severity: high)

Rules (a) and (b): in the 'Setup conda environment with python' step, `${{ inputs.default-packages }} \` is interpolated directly into the conda create command (rule a). `${ENV_FILE_FLAG} \` is also expanded without quotes, and it is built from the environment-file input (`ENV_FILE_FLAG="--file ${ENV_FILE}"`) with no shellcheck SC2086/SC2206 directive (rule b). Fix: move default-packages into an env var and expand it as a hardened array, and pass the env file as quoted separate arguments.

Locations:

- `action.yml:153`
- `action.yml:151`

### github-env-injection (severity: high)

The 'Update GitHub path to include miniconda install' step writes values built from inherited process env vars (RUNNER_TEMP, PATH) to $GITHUB_PATH (`echo "${MINICONDA_INSTALL_PATH}/bin" >> $GITHUB_PATH`) and to $GITHUB_ENV (`echo "PATH=${MINICONDA_INSTALL_PATH}/bin:${PATH}"`, `echo "CONDA_EXE=..."`). These are written without the `printf '%s' ... | tr -d '\n\r'` sanitization step.

Locations:

- `action.yml:100`
- `action.yml:104`

### github-env-injection (severity: high)

The 'Clone the base conda environment and update GitHub env' step writes CONDA_ENV, CONDA_PREFIX, CONDA_RUN and CONDA_INSTALL to $GITHUB_ENV without newline sanitization. CONDA_PREFIX is built from inherited env vars (RUNNER_TEMP, GITHUB_RUN_ID), and CONDA_RUNTIME comes from `which conda`, which depends on the inherited PATH.

Locations:

- `action.yml:200`
- `action.yml:202`
- `action.yml:203`
- `action.yml:204`

### unpinned-uses (severity: high)

Composite action steps use mutable tag refs instead of full commit SHAs: `uses: actions/cache@v3` ('Setup miniconda cache') and `uses: actions/cache@v3` ('Setup miniconda env cache').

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

Moved inputs.default-packages into env in the 'Get date' and 'Setup conda environment' steps. The checksum now uses printf '%s' "$DEFAULT_PACKAGES". The conda create command splits the value into an array with the quote-aware xargs pattern, the same way upstream's inlined expression was split. ENV_FILE_FLAG and CONDA_EXTRA_FLAGS are now arrays, so --file and the file path are passed as separate quoted arguments. Quoted the case expression on "${RUNNER_OS}-${ARCH}". Every value written to GITHUB_PATH or GITHUB_ENV in both steps is now stripped of newlines with tr -d '\n\r' first. Pinned both actions/cache@v3 uses to 6f8efc29b200d32929f49075959781ed54ec270c, with a # v3 comment. Side effect: the default_packages_checksum, and so the cache key, may differ slightly from upstream's, so the first run after this change may miss the cache.

