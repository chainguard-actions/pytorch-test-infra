<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-miniconda/v20261214-225716

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-miniconda/v20261214-225716** was hardened automatically. 7 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the 'Get date' step puts `${{ inputs.default-packages }}` straight into the run script: `echo "default_packages_checksum=$(echo -n ${{ inputs.default-packages }} | md5sum ...)" >> "${GITHUB_OUTPUT}"`. The input is substituted into the script text before the shell runs it, so a caller-supplied value can run commands. Pass it through an env var instead and quote that variable.

Locations:

- `action.yml:43`

### script-injection (severity: high)

Rule (a): the 'Setup conda environment with python' step puts `${{ inputs.default-packages }}` straight into the run script as a bare argument to `conda create`. Rule (b): the same step also expands `${ENV_FILE_FLAG}` unquoted (line 152). That variable is built from the ENV_FILE input (`ENV_FILE_FLAG="--file ${ENV_FILE}"`), and this is a command argument, not an array assignment with a shellcheck directive, so the exception does not apply.

Locations:

- `action.yml:154`
- `action.yml:152`

### script-injection (severity: high)

Rule (b): the 'Install miniconda' step uses `case ${RUNNER_OS}-${ARCH} in` with no quotes. ARCH comes from the env var `${{ steps.arch.outputs.arch }}`, which is a step output, and RUNNER_OS is inherited process env. Both need double quotes: `case "${RUNNER_OS}-${ARCH}" in`.

Locations:

- `action.yml:74`

### github-env-injection (severity: high)

The 'Update GitHub path to include miniconda install' step writes the inherited PATH variable, plus a path built from inherited RUNNER_TEMP, to $GITHUB_ENV and $GITHUB_PATH without the newline-stripping step first (`echo "PATH=${MINICONDA_INSTALL_PATH}/bin:${PATH}"` and `echo "${MINICONDA_INSTALL_PATH}/bin" >> $GITHUB_PATH`). Neither value is set by this script, and $GITHUB_PATH is not quoted. Run `printf '%s' ... | tr -d '\n\r'` on each value before the write.

Locations:

- `action.yml:100`
- `action.yml:104`

### unpinned-uses (severity: high)

Two composite steps reference actions by a mutable tag rather than a full commit SHA: `uses: actions/cache@v3` (Setup miniconda cache, line 60) and `uses: actions/cache@v3` (Setup miniconda env cache, line 120).

Locations:

- `action.yml:60`
- `action.yml:120`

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

I fixed all the findings in hardened/action/action.yml. Nothing has been run or tested yet.

- **Pinned actions:** both `actions/cache@v3` lines now use the full commit SHA 6f8efc29b200d32929f49075959781ed54ec270c, with `# v3` kept as a comment.
- **default-packages input:** it no longer goes straight into the scripts. The 'Get date' and 'Setup conda environment' steps now read it from an env var (DEFAULT_PACKAGES) and split it into a list with the quote-aware xargs method. Upstream pasted the input straight into the script, which honoured quotes the same way, so the packages should be split as before. One difference: upstream's shell would also have expanded `*` wildcards in the value, and this split leaves them as plain text.
- **Checksum:** it is still `echo -n` of the package words joined by single spaces, so the cache keys should match upstream's.
- **Environment file flag:** ENV_FILE_FLAG is now a list, `(--file "$ENV_FILE")`, expanded with quotes. A file path containing spaces now stays one argument.
- **CONDA_EXTRA_FLAGS:** this variable was always empty and was passed unquoted, so I took it out of the `conda create` command. The empty assignment is still there.
- **Install miniconda step:** the `case` value is now quoted: `case "${RUNNER_OS}-${ARCH}"`.
- **PATH update step:** newlines and carriage returns are stripped from the miniconda install path and from PATH before they are written. `$GITHUB_PATH` is now quoted.

### Iteration 2

**Fixes applied:** github-env-injection

**Notes:**

In the 'Clone the base conda environment and update GitHub env' step, CONDA_PREFIX and CONDA_RUNTIME are now passed through printf '%s' ... | tr -d '\n\r' into SAFE_* variables. The CONDA_ENV, CONDA_PREFIX, CONDA_RUN and CONDA_INSTALL lines written to $GITHUB_ENV now use those cleaned values. Both inputs are assigned plain variables, so no command's exit status is masked. Nothing was run to test this; the written values are the same as before unless they contained a newline.

