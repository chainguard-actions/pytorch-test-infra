<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-miniconda/v20261215-021312

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-miniconda/v20261215-021312** was hardened automatically. 8 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the step 'Get date' puts an expression straight into the run: script: `echo "default_packages_checksum=$(echo -n ${{ inputs.default-packages }} | md5sum | awk '{print $1}' )" >> "${GITHUB_OUTPUT}"`. The input value is substituted into the shell text before the shell runs, so a crafted value can run commands. Fix: pass inputs.default-packages through an env: variable and expand it double-quoted.

Locations:

- `action.yml:43`

### script-injection (severity: high)

Rule (b): the step 'Install miniconda' expands the env var ARCH without quotes in a case statement: `case ${RUNNER_OS}-${ARCH} in`. ARCH comes from steps.arch.outputs.arch. Fix: quote it, as in `case "${RUNNER_OS}-${ARCH}" in`.

Locations:

- `action.yml:74`

### script-injection (severity: high)

Rule (a): the step 'Setup conda environment with python' puts `${{ inputs.default-packages }}` straight into the conda create command line. Rule (b): the same step also expands `${ENV_FILE_FLAG}` without quotes (line 151). That variable is built from the environment-file input (`ENV_FILE_FLAG="--file ${ENV_FILE}"`), so it is workflow-controlled.

Locations:

- `action.yml:153`
- `action.yml:151`

### github-env-injection (severity: high)

The step 'Update GitHub path to include miniconda install' writes inherited process env vars (PATH and RUNNER_TEMP) to $GITHUB_ENV and $GITHUB_PATH without the `printf '%s' ... | tr -d '\n\r'` sanitization step: `echo "PATH=${MINICONDA_INSTALL_PATH}/bin:${PATH}"` and `echo "${MINICONDA_INSTALL_PATH}/bin" >> $GITHUB_PATH`. In a composite action the calling workflow controls these env vars.

Locations:

- `action.yml:104`
- `action.yml:100`

### github-env-injection (severity: high)

The step 'Clone the base conda environment and update GitHub env' writes values built from inherited env vars (RUNNER_TEMP and GITHUB_RUN_ID, through CONDA_PREFIX) to $GITHUB_ENV without the `printf '%s' ... | tr -d '\n\r'` sanitization step, e.g. `echo "CONDA_ENV=${CONDA_PREFIX}" >> "${GITHUB_ENV}"` and the CONDA_PREFIX, CONDA_RUN and CONDA_INSTALL writes.

Locations:

- `action.yml:200`

### unpinned-uses (severity: high)

These action references use a mutable tag instead of a 40-character commit SHA: `uses: actions/cache@v3` (line 60) and `uses: actions/cache@v3` (line 119).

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

I fixed all eight findings in action.yml. Nothing was run to test the changes.

- **Pinned actions:** both actions/cache@v3 references are now pinned to commit 6f8efc29b200d32929f49075959781ed54ec270c, with a # v3 comment.
- **Get date step:** inputs.default-packages now comes in through the DEFAULT_PACKAGES env var, and its checksum is taken with printf '%s' "$DEFAULT_PACKAGES". With the default value the checksum, and so the cache key, is unchanged. A value with repeated spaces or quotes would give a different checksum than before, which only means one cache miss.
- **Install miniconda step:** the case statement now quotes "${RUNNER_OS}-${ARCH}".
- **Setup conda environment step:** default-packages now comes in through an env var too. Because the original pasted the value straight into the script, the shell respected quotes in it, so I split it into a list the same way, with xargs. There is an empty-value check and a check that stops the step on an unmatched quote. The --file flag is now a bash list, so the file path stays a single argument. I removed the unused, always-empty CONDA_EXTRA_FLAGS variable.
- **Update GitHub path step:** the miniconda path and the inherited PATH have newlines stripped (printf | tr -d '\n\r') before they are written to GITHUB_PATH and GITHUB_ENV.
- **Clone the base conda environment step:** CONDA_PREFIX and the conda path have newlines stripped the same way before the CONDA_ENV, CONDA_PREFIX, CONDA_RUN and CONDA_INSTALL lines are written to GITHUB_ENV.

