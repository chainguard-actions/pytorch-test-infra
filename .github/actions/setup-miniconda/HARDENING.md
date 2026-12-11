<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-miniconda/v20261211-003156

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-miniconda/v20261211-003156** was hardened automatically. 7 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Composite steps reference actions by a mutable tag instead of a 40-character commit SHA: `uses: actions/cache@v3` (line 60) and `uses: actions/cache@v3` (line 119).

Locations:

- `action.yml:60`
- `action.yml:119`

### script-injection (severity: high)

Rule (a) in the 'Get date' step. An input expression is placed directly inside the run script: `echo "default_packages_checksum=$(echo -n ${{ inputs.default-packages }} | md5sum | awk '{print $1}' )" >> "${GITHUB_OUTPUT}"`. A caller-supplied default-packages value containing $(...), ; or backticks would run as shell code. Pass it in through an env var and quote it.

Locations:

- `action.yml:43`

### script-injection (severity: high)

Rule (a) in the 'Setup conda environment with python' step. `${{ inputs.default-packages }} \` is placed directly into the conda create command. Also rule (b): `${ENV_FILE_FLAG} \` (line 151) expands unquoted, and its value comes from the environment-file input (`ENV_FILE_FLAG="--file ${ENV_FILE}"`). The input value gets word-split and glob-expanded.

Locations:

- `action.yml:153`
- `action.yml:151`

### script-injection (severity: high)

Rule (b) in the 'Install miniconda' step. `case ${RUNNER_OS}-${ARCH} in` expands unquoted env vars. ARCH comes from `${{ steps.arch.outputs.arch }}`, which is a step output. Quote it: `case "${RUNNER_OS}-${ARCH}" in`.

Locations:

- `action.yml:74`

### github-env-injection (severity: high)

The 'Update GitHub path to include miniconda install' step copies the inherited process env var PATH into $GITHUB_ENV without the required sanitization: `echo "PATH=${MINICONDA_INSTALL_PATH}/bin:${PATH}"` inside a `{ ... } >> "${GITHUB_ENV}"` block. PATH comes from the calling workflow and is not set in this script. Run it through `printf '%s' "$PATH" | tr -d '\n\r'` before the write.

Locations:

- `action.yml:104`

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

**Fixes applied:** unpinned-uses, script-injection, github-env-injection, static-inline-injection

**Notes:**

I fixed all seven findings in action.yml. Nothing has been run or tested yet.

- **Pinned actions:** both `actions/cache@v3` references now use the full commit SHA `6f8efc29b200d32929f49075959781ed54ec270c`, with `# v3` kept as a comment. I got the SHA from the lookup tool.
- **default-packages input:** in both the 'Get date' step and the conda-create step, the value now comes in through a `DEFAULT_PACKAGES` env var. It is split into separate arguments the same way upstream's shell split it, including honouring quotes. Nothing in the value is run as code, and an unmatched quote stops the step with an error. The checksum is still built by joining the words with single spaces, so cache keys come out the same as upstream.
- **Environment-file flag:** `ENV_FILE_FLAG` is now a list that keeps `--file` and the path as two separate arguments, so a path is no longer split on spaces or expanded as a wildcard. `CONDA_EXTRA_FLAGS` is now a list too.
- **Install miniconda step:** the `case` value is now quoted: `case "${RUNNER_OS}-${ARCH}" in`.
- **PATH write:** newlines and carriage returns are removed from the inherited `PATH` before it is written to `GITHUB_ENV`.

