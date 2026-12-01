<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-miniconda/v20261130-235633

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-miniconda/v20261130-235633** was hardened automatically. 7 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the 'Get date' step puts an expression straight into the run: script: `echo "default_packages_checksum=$(echo -n ${{ inputs.default-packages }} | md5sum | awk '{print $1}' )" >> "${GITHUB_OUTPUT}"`. Whoever calls the action controls inputs.default-packages, and the value is inserted into the shell script before bash parses it.

Locations:

- `action.yml:42`

### script-injection (severity: high)

Rule (a) and rule (b) in the 'Setup conda environment with python' step. (a) `${{ inputs.default-packages }} \` is inserted straight into the conda create command line. (b) `${ENV_FILE_FLAG} \` is expanded without quotes. ENV_FILE_FLAG is built as "--file ${ENV_FILE}" from inputs.environment-file, so it holds workflow-controlled data. There is no SC2086/SC2206 shellcheck directive on that line or the line above, and it is not an array assignment.

Locations:

- `action.yml:153`
- `action.yml:151`

### script-injection (severity: high)

Rule (b) in the 'Install miniconda' step: `case ${RUNNER_OS}-${ARCH} in` expands ARCH without quotes. ARCH comes from the env value ${{ steps.arch.outputs.arch }}, which is workflow-controlled data. Quote it as `case "${RUNNER_OS}-${ARCH}" in`.

Locations:

- `action.yml:73`

### github-env-injection (severity: high)

The 'Update GitHub path to include miniconda install' composite step writes `echo "PATH=${MINICONDA_INSTALL_PATH}/bin:${PATH}"` to $GITHUB_ENV. PATH is inherited from the calling workflow and the script does not set it. The value goes to the file with no `printf '%s' ... | tr -d '\n\r'` step first.

Locations:

- `action.yml:103`

### unpinned-uses (severity: high)

action.yml has composite steps pinned to a mutable tag rather than a 40-character commit SHA: `uses: actions/cache@v3` (Setup miniconda cache) and `uses: actions/cache@v3` (Setup miniconda env cache).

Locations:

- `action.yml:59`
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

I fixed all seven findings in hardened/action/action.yml. Nothing was run or tested.

- **Checksum step (`Get date`):** `inputs.default-packages` now comes in through `env:` (`DEFAULT_PACKAGES`). It is split into words the same way the shell split the inline text before, quotes included, using the xargs approach. The words are joined with single spaces and hashed, so the checksum should match upstream's `echo -n` output.
- **`conda create` step:** the default packages are split the same way into an array and passed as `"${DEFAULT_PACKAGES_ARGS[@]}"`. `ENV_FILE_FLAG` is now an array, `(--file "$ENV_FILE")`, so a file path containing spaces stays one argument. I removed `CONDA_EXTRA_FLAGS` because it was always empty.
- **Install step:** the `case` subject is now quoted: `"${RUNNER_OS}-${ARCH}"`.
- **PATH update step:** the PATH value has `\n` and `\r` stripped (`printf '%s' ... | tr -d '\n\r'`) before it is written to `$GITHUB_ENV`.
- **Pinned actions:** both `actions/cache@v3` uses now point to `6f8efc29b200d32929f49075959781ed54ec270c # v3`, a SHA I looked up rather than guessed.

One small behaviour change: upstream's inline expansion also treated package specs as filename patterns (e.g. `*`) and shell operators (e.g. `>`). The new split passes them through as literal text, which is the safer behaviour.

