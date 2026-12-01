<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-miniconda/v20261130-221525

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-miniconda/v20261130-221525** was hardened automatically. 7 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the 'Get date' step puts an input expression straight into the run script: `echo "default_packages_checksum=$(echo -n ${{ inputs.default-packages }} | md5sum | awk '{print $1}' )" >> "${GITHUB_OUTPUT}"`. The value is substituted into the script before bash runs it, so shell metacharacters in the input are executed as commands. Fix: pass the input through env (e.g. DEFAULT_PACKAGES) and quote it: `printf '%s' "$DEFAULT_PACKAGES" | md5sum`.

Locations:

- `action.yml:43`

### script-injection (severity: high)

Rule (a): the 'Setup conda environment with python' step puts `${{ inputs.default-packages }}` straight into the `conda create` command. Rule (b): the same step also expands `${ENV_FILE_FLAG}` unquoted. That variable holds the workflow-controlled `ENV_FILE` input (`ENV_FILE_FLAG="--file ${ENV_FILE}"`). Fix: pass default-packages through env and build the arguments as a bash array, e.g. `ENV_FILE_ARGS=(--file "$ENV_FILE")` expanded as `"${ENV_FILE_ARGS[@]}"`. For the package list, use a shellcheck-annotated array assignment.

Locations:

- `action.yml:151`
- `action.yml:153`

### script-injection (severity: high)

Rule (b): the 'Install miniconda' step expands the step-output-derived env var ARCH unquoted in a case word: `case ${RUNNER_OS}-${ARCH} in`. Quote it: `case "${RUNNER_OS}-${ARCH}" in`.

Locations:

- `action.yml:74`

### github-env-injection (severity: high)

The 'Update GitHub path to include miniconda install' step writes the inherited, workflow-controlled `PATH` env var (and a path built from RUNNER_TEMP) to $GITHUB_ENV with no sanitization: `echo "PATH=${MINICONDA_INSTALL_PATH}/bin:${PATH}"` inside `{ ... } >> "${GITHUB_ENV}"`. It also writes to `$GITHUB_PATH` unquoted. Strip newlines first with `printf '%s' ... | tr -d '\n\r'`.

Locations:

- `action.yml:104`

### unpinned-uses (severity: high)

action.yml references composite steps by mutable tag, not a full commit SHA: `uses: actions/cache@v3` (Setup miniconda cache) and `uses: actions/cache@v3` (Setup miniconda env cache). Pin both to a 40-character commit SHA.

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

All findings were in action.yml, and all are fixed there:
- Pinned both actions/cache@v3 steps to commit 6f8efc29b200d32929f49075959781ed54ec270c (# v3).
- Moved inputs.default-packages into env: DEFAULT_PACKAGES in the 'Get date' and 'Setup conda environment' steps. Upstream pasted the input straight into the script, so the shell honoured quotes in it. To keep that behaviour, the value is now split into a bash array with the quote-aware xargs method: an empty-value guard, an 'xargs -r true' check that fails on an unmatched quote, and the read -d '' loop. The checksum is computed over the array joined with single spaces, the same string upstream's 'echo -n' produced, so cache keys don't change.
- Replaced ENV_FILE_FLAG with an ENV_FILE_ARGS array (--file "$ENV_FILE"). Removed CONDA_EXTRA_FLAGS, which was always empty.
- Quoted the case word: "${RUNNER_OS}-${ARCH}".
- Removed newlines and carriage returns from the install path and PATH before writing them to GITHUB_ENV and GITHUB_PATH, and quoted $GITHUB_PATH.

### Iteration 2

**Fixes applied:** github-env-injection

**Notes:**

In the 'Clone the base conda environment and update GitHub env' step, CONDA_PREFIX and CONDA_RUNTIME now have newlines and carriage returns stripped with printf '%s' | tr -d '\n\r' before they are written to $GITHUB_ENV. This is the same approach the 'Update GitHub path' step already uses. Both values are captured into variables before sanitizing, so if `which conda` fails the step still stops under errexit. Nothing else in the step changed.

