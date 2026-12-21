<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-miniconda/v20261218-182821

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-miniconda/v20261218-182821** was hardened automatically. 7 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the 'Get date' step puts an expression straight into the run script: `echo "default_packages_checksum=$(echo -n ${{ inputs.default-packages }} | md5sum | awk '{print $1}' )" >> "${GITHUB_OUTPUT}"`. The caller controls inputs.default-packages, and the value is pasted into the script before bash parses it.

Locations:

- `action.yml:43`

### script-injection (severity: high)

Rule (b): the 'Install miniconda' step expands workflow-controlled env vars without quotes: `case ${RUNNER_OS}-${ARCH} in`. ARCH comes from steps.arch.outputs.arch and RUNNER_OS is inherited, so both should be double-quoted.

Locations:

- `action.yml:74`

### script-injection (severity: high)

The 'Setup conda environment with python' step breaks two rules. Rule (a): `${{ inputs.default-packages }} \` is interpolated straight into the run script. Rule (b): `${ENV_FILE_FLAG} \` is expanded without quotes, and its value comes from inputs.environment-file (`ENV_FILE_FLAG="--file ${ENV_FILE}"`).

Locations:

- `action.yml:153`
- `action.yml:151`

### unpinned-uses (severity: high)

Two uses: references in action.yml point to a mutable tag, not a full commit SHA: `uses: actions/cache@v3` (Setup miniconda cache) and `uses: actions/cache@v3` (Setup miniconda env cache).

Locations:

- `action.yml:60`
- `action.yml:119`

### github-env-injection (severity: high)

The 'Update GitHub path to include miniconda install' step copies the inherited process env var PATH into $GITHUB_ENV without stripping newlines: `echo "PATH=${MINICONDA_INSTALL_PATH}/bin:${PATH}"` inside a block written with `>> "${GITHUB_ENV}"`. In a composite action the calling workflow controls PATH, and no `printf '%s' ... | tr -d '\n\r'` step runs before the write.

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

**Fixes applied:** script-injection, unpinned-uses, github-env-injection, static-inline-injection

**Notes:**

All seven findings are fixed in action.yml. I haven't run the action to test the changes.

- **default-packages input (Get date step and conda create step):** both steps now take the input from env: as DEFAULT_PACKAGES. Upstream pasted the value straight into the script, where the shell honoured any quotes in it, so it is now split into an array with the same quote-aware rules. A value with an unmatched quote now makes the step fail instead of silently dropping the rest of the list. The checksum is still computed by echoing the same split words, so it matches upstream and existing cache keys stay valid.
- **Environment-file flag:** it is now an array, `(--file "$ENV_FILE")`, so the flag and the path stay separate arguments. One small change in behaviour: a file path containing spaces is now passed as one argument, where upstream split it into several. CONDA_EXTRA_FLAGS is also an empty array now. All three arrays use the `${a[@]+"${a[@]}"}` form so an empty one adds no argument at all.
- **Install miniconda step:** `case "${RUNNER_OS}-${ARCH}"` is now quoted.
- **actions/cache:** both uses are pinned to 6f8efc29b200d32929f49075959781ed54ec270c, which `v3` currently points to, with a `# v3` comment.
- **PATH written to $GITHUB_ENV:** newlines are stripped with `printf '%s' ... | tr -d '\n\r'` before the write. I also quoted `$GITHUB_PATH` in the same step.

### Iteration 2

**Fixes applied:** github-env-injection

**Notes:**

Both findings are fixed in action.yml. Every path written to $GITHUB_PATH or $GITHUB_ENV now has newlines and carriage returns stripped (printf '%s' | tr -d '\n\r') before the write.

- Step 'Update GitHub path to include miniconda install': the install path is cleaned once into SAFE_INSTALL_PATH. That clean copy feeds the $GITHUB_PATH entry, the PATH= line and the CONDA_EXE= line.
- Step 'Clone the base conda environment and update GitHub env': CONDA_PREFIX and CONDA_RUNTIME are cleaned into SAFE_CONDA_PREFIX and SAFE_CONDA_RUNTIME. Those copies feed the CONDA_ENV, CONDA_PREFIX, CONDA_RUN and CONDA_INSTALL writes.

Each clean copy is made from a variable the script had already set, never from a command run inside the cleaning step, so a failing command still stops the step under errexit. Paths without newlines come out unchanged. Nothing was run to test these edits.

