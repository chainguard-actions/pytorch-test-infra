<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-miniconda/v20261130-212134

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-miniconda/v20261130-212134** was hardened automatically. 7 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the 'Get date' step puts an expression straight into run: `echo "default_packages_checksum=$(echo -n ${{ inputs.default-packages }} | md5sum | awk '{print $1}' )" >> "${GITHUB_OUTPUT}"`. The input is pasted into the shell script before it runs, so a crafted value can run arbitrary commands.

Locations:

- `action.yml:43`

### script-injection (severity: high)

Rule (a): the 'Setup conda environment with python' step puts `${{ inputs.default-packages }} \` straight into the run: script as arguments to `conda create`. Rule (b): the same step also expands `${ENV_FILE_FLAG}` unquoted. That variable is built from the untrusted input ENV_FILE (inputs.environment-file) as `ENV_FILE_FLAG="--file ${ENV_FILE}"`.

Locations:

- `action.yml:153`
- `action.yml:151`

### script-injection (severity: high)

Rule (b): the 'Install miniconda' step expands ARCH unquoted in `case ${RUNNER_OS}-${ARCH} in`. ARCH comes from steps.arch.outputs.arch, a workflow context value, so the expansion must be double-quoted: `case "${RUNNER_OS}-${ARCH}" in`.

Locations:

- `action.yml:74`

### github-env-injection (severity: high)

The 'Update GitHub path to include miniconda install' step writes `echo "PATH=${MINICONDA_INSTALL_PATH}/bin:${PATH}"` into $GITHUB_ENV. PATH is inherited from the calling workflow and is not cleaned with `printf '%s' ... | tr -d '\n\r'` first. A value containing a newline could inject extra environment variables.

Locations:

- `action.yml:104`

### unpinned-uses (severity: high)

Two composite steps pin to a tag instead of a 40-character commit SHA: `uses: actions/cache@v3` ('Setup miniconda cache') and `uses: actions/cache@v3` ('Setup miniconda env cache').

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

**Fixes applied:** script-injection, static-inline-injection, github-env-injection, unpinned-uses

**Notes:**

Fixed in action.yml:
- default-packages now comes in through env: in both the 'Get date' step and the 'Setup conda environment' step. Upstream pasted the input straight into the script, so the shell honoured quotes in it. To keep that, each step splits the value into an array with the quote-aware xargs method: an empty value is skipped, 'xargs -r true' stops the step on an unmatched quote, and the split uses the shell's built-in printf. The checksum still uses 'echo -n' on the split words, so cache keys come out the same as before.
- ENV_FILE_FLAG is now an array, (--file "$ENV_FILE"), expanded as "${ENV_FILE_FLAG[@]}". I removed CONDA_EXTRA_FLAGS, which was always empty.
- The case statement in the 'Install miniconda' step is now quoted: case "${RUNNER_OS}-${ARCH}".
- The PATH value written to GITHUB_ENV has newlines and carriage returns stripped with printf | tr -d '\n\r' first. I also quoted $GITHUB_PATH.
- Both actions/cache@v3 uses are pinned to 6f8efc29b200d32929f49075959781ed54ec270c # v3. I looked the SHA up rather than guessing it.
Nothing was run to test these changes.

