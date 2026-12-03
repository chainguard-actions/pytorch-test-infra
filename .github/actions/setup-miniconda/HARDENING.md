<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-miniconda/v20261203-022143

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-miniconda/v20261203-022143** was hardened automatically. 7 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the 'Get date' step puts the input expression straight into the shell script: `echo "default_packages_checksum=$(echo -n ${{ inputs.default-packages }} | md5sum | awk '{print $1}' )" >> "${GITHUB_OUTPUT}"`. The input value is substituted into the script text before the shell runs, so a value containing $(...), `;` or backticks runs as a command.

Locations:

- `action.yml:43`

### script-injection (severity: high)

Rule (a): the 'Setup conda environment with python' step puts `${{ inputs.default-packages }}` directly into the `conda create` command. Rule (b) also fails in this step: `${ENV_FILE_FLAG} \` expands without quotes. ENV_FILE_FLAG is built from the workflow-controlled ENV_FILE input (`ENV_FILE_FLAG="--file ${ENV_FILE}"`), so this is not an exempt array assignment.

Locations:

- `action.yml:153`
- `action.yml:151`

### script-injection (severity: high)

Rule (b): the 'Install miniconda' step has `case ${RUNNER_OS}-${ARCH} in` with no quotes. ARCH comes from `${{ steps.arch.outputs.arch }}` and RUNNER_OS is an inherited env var, so both need double quotes.

Locations:

- `action.yml:74`

### github-env-injection (severity: high)

Case (e): the 'Update GitHub path to include miniconda install' step forwards the inherited process env var PATH, which the calling workflow can set, into $GITHUB_ENV with `echo "PATH=${MINICONDA_INSTALL_PATH}/bin:${PATH}"` inside a block redirected to "${GITHUB_ENV}". It does not run `printf '%s' ... | tr -d '\n\r'` first, so a newline in the value can inject extra env entries. The same step also writes the path built from RUNNER_TEMP to $GITHUB_PATH without sanitizing it.

Locations:

- `action.yml:104`
- `action.yml:100`

### unpinned-uses (severity: high)

These composite steps reference actions by a mutable tag instead of a full 40-character commit SHA: `uses: actions/cache@v3` (Setup miniconda cache) and `uses: actions/cache@v3` (Setup miniconda env cache).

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

I fixed all seven findings in action.yml. Nothing was run or tested here, so the changes still need a real workflow run to confirm them.

- **Unpinned actions:** both `actions/cache@v3` steps are now pinned to commit 6f8efc29b200d32929f49075959781ed54ec270c, with a `# v3` comment.
- **default-packages input:** the 'Get date' and 'Setup conda environment' steps no longer paste this input into the script. It goes into the step's env as DEFAULT_PACKAGES and is split into a list with the quote-aware xargs method. This keeps the splitting upstream had, since GitHub pasted the text in before the shell read it, and a value with an unmatched quote now stops the step with an error. The checksum is now taken over that list joined by single spaces. For the default value it should be the same string as before.
- **conda create arguments:** the env-file flag is now an array, `(--file "$ENV_FILE")`, and the package list and the always-empty CONDA_EXTRA_FLAGS are passed the same way. One behaviour change: an environment-file path containing spaces now reaches conda as one argument, where upstream's unquoted form split it in pieces.
- **Install miniconda:** the `case "${RUNNER_OS}-${ARCH}"` line is now quoted.
- **PATH and GITHUB_PATH writes:** newlines and carriage returns are now stripped from the miniconda install path and from the inherited PATH before they are written to `$GITHUB_PATH` and `$GITHUB_ENV`, and `$GITHUB_PATH` is now quoted.

### Iteration 2

**Fixes applied:** github-env-injection

**Notes:**

I fixed the finding in action.yml, in the step 'Clone the base conda environment and update GitHub env'. Before anything is written to $GITHUB_ENV, CONDA_PREFIX and CONDA_RUNTIME now go through printf '%s' ... | tr -d '\n\r' into SAFE_CONDA_PREFIX and SAFE_CONDA_RUNTIME. The CONDA_ENV, CONDA_PREFIX, CONDA_RUN and CONDA_INSTALL writes now use those copies. The step's commands still use the original values, so it behaves as before. I haven't run the action or its tests. I confirmed that only lines that write to $GITHUB_ENV changed, plus the two lines above them that build the stripped copies.

