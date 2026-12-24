<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-miniconda/v20261223-191820

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-miniconda/v20261223-191820** was hardened automatically. 7 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): an expression is placed straight into a run: script in the 'Get date' step: `echo "default_packages_checksum=$(echo -n ${{ inputs.default-packages }} | md5sum ...)" >> "${GITHUB_OUTPUT}"`. The input is pasted into the shell script before bash parses it, so shell metacharacters in the value run as commands. Fix: pass it through env (e.g. DEFAULT_PACKAGES) and quote it.

Locations:

- `action.yml:43`

### script-injection (severity: high)

Rule (a): an expression is placed straight into the run: script in the 'Setup conda environment with python' step: `${{ inputs.default-packages }} \` is passed to conda create. Rule (b) also applies: `${ENV_FILE_FLAG} \` is expanded unquoted, and it is built from the environment-file input (ENV_FILE_FLAG="--file ${ENV_FILE}"). Fix: move default-packages into env and use a quoted array, e.g. read the list into an array under a shellcheck SC2206 directive. Build ENV_FILE_FLAG as an array too.

Locations:

- `action.yml:153`
- `action.yml:151`

### script-injection (severity: high)

Rule (b): in the 'Install miniconda' step, `case ${RUNNER_OS}-${ARCH} in` expands ARCH unquoted. ARCH comes from steps.arch.outputs.arch, which can hold arbitrary `uname -m` output. Fix: quote it as `case "${RUNNER_OS}-${ARCH}" in`.

Locations:

- `action.yml:74`

### github-env-injection (severity: high)

The 'Update GitHub path to include miniconda install' step writes `echo "PATH=${MINICONDA_INSTALL_PATH}/bin:${PATH}"` to $GITHUB_ENV. PATH is inherited from the calling workflow and this script does not set it, so a value containing newlines could inject extra env entries. Fix: strip newlines first with printf '%s' ... | tr -d '\n\r'.

Locations:

- `action.yml:104`

### unpinned-uses (severity: high)

action.yml has composite steps pinned to a mutable tag instead of a full commit SHA: `uses: actions/cache@v3` (Setup miniconda cache) and `uses: actions/cache@v3` (Setup miniconda env cache).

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

Moved inputs.default-packages into env (DEFAULT_PACKAGES) in both steps that used it. Because upstream pasted the input straight into the script, it is now split with the quote-aware xargs method (with a guard for empty values and a check for unmatched quotes). For the default value the checksum comes out the same: the tokens are joined with single spaces, like upstream's echo -n. conda create now gets the package list from a quoted array. ENV_FILE_FLAG is now an array (--file "$ENV_FILE"). Added quotes to case "${RUNNER_OS}-${ARCH}". PATH is stripped of newlines before it is written to GITHUB_ENV, and $GITHUB_PATH is now quoted. Pinned both actions/cache@v3 uses to commit 6f8efc29b200d32929f49075959781ed54ec270c (# v3).

