<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-miniconda/v20261201-180602

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-miniconda/v20261201-180602** was hardened automatically. 7 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): an input expression is placed straight into the run script of the 'Get date' step: `echo "default_packages_checksum=$(echo -n ${{ inputs.default-packages }} | md5sum | awk '{print $1}' )" >> "${GITHUB_OUTPUT}"`. To fix, pass the input through an env var and quote it, e.g. `printf '%s' "$DEFAULT_PACKAGES" | md5sum`.

Locations:

- `action.yml:43`

### script-injection (severity: high)

Rule (a): an input expression is placed straight into the run script of the 'Setup conda environment with python' step: `${{ inputs.default-packages }} \` in the conda create command. Rule (b): the step also expands `${ENV_FILE_FLAG}` unquoted (line 151), and that value is built from inputs.environment-file (`ENV_FILE_FLAG="--file ${ENV_FILE}"`). It is not the array-assignment form covered by a shellcheck exemption. To fix, pass default-packages through an env var, split it with an array assignment that carries a shellcheck SC2206 directive, and pass `--file "$ENV_FILE"` as quoted arguments.

Locations:

- `action.yml:153`
- `action.yml:151`

### script-injection (severity: high)

Rule (b): in the 'Install miniconda' step, the case subject is unquoted: `case ${RUNNER_OS}-${ARCH} in`. ARCH comes from steps.arch.outputs.arch, which is workflow-controlled data. It should be written as `case "${RUNNER_OS}-${ARCH}" in`.

Locations:

- `action.yml:74`

### github-env-injection (severity: high)

The 'Update GitHub path to include miniconda install' step writes values built from inherited process env vars to special environment files with no `printf '%s' ... | tr -d '\n\r'` sanitization. `echo "PATH=${MINICONDA_INSTALL_PATH}/bin:${PATH}" >> "${GITHUB_ENV}"` forwards the inherited PATH, which the calling workflow controls, and `echo "${MINICONDA_INSTALL_PATH}/bin" >> $GITHUB_PATH` writes a value derived from the inherited RUNNER_TEMP. Neither is sanitized for newlines, and `$GITHUB_PATH` is not quoted.

Locations:

- `action.yml:104`
- `action.yml:100`

### unpinned-uses (severity: high)

Composite steps use tags instead of commit SHAs: `uses: actions/cache@v3` (Setup miniconda cache) and `uses: actions/cache@v3` (Setup miniconda env cache).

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

I fixed all findings in action.yml. The inputs.default-packages input now reaches the 'Get date' and 'Setup conda environment' steps through env vars instead of being pasted into the script. Upstream had pasted it inline, so the shell honoured quotes in it; to keep that, I split it into an array with the quote-aware xargs method (empty guard and unmatched-quote check included). For the cache checksum the split words are joined with single spaces, matching what upstream's echo -n hashed. The env-file flag is now an array holding --file and the quoted path. CONDA_EXTRA_FLAGS, always empty in upstream, is now an empty array. The case subject in 'Install miniconda' is quoted. GITHUB_PATH and GITHUB_ENV writes now strip newlines with printf | tr -d '\n\r', and $GITHUB_PATH is quoted. Both actions/cache@v3 uses are pinned to 6f8efc29b200d32929f49075959781ed54ec270c # v3. Nothing was run or tested.

### Iteration 2

**Fixes applied:** github-env-injection

**Notes:**

In action.yml, the step 'Clone the base conda environment and update GitHub env' now strips newlines from CONDA_PREFIX and CONDA_RUNTIME before writing them to $GITHUB_ENV. Each value is captured in its own plain assignment using printf '%s' | tr -d '\n\r', and the sanitized copies are what get written to CONDA_ENV, CONDA_PREFIX, CONDA_RUN and CONDA_INSTALL. Nothing else in the step changed. This edit has not been run or re-scanned.

