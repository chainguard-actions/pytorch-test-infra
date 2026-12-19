<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-miniconda/v20261219-021841

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-miniconda/v20261219-021841** was hardened automatically. 7 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the 'Get date' step puts an expression straight into a run: script: `echo "default_packages_checksum=$(echo -n ${{ inputs.default-packages }} | md5sum | awk '{print $1}' )" >> "${GITHUB_OUTPUT}"`. Shell metacharacters in the input get executed. Move the input into an env: var (e.g. DEFAULT_PACKAGES) and reference it as "$DEFAULT_PACKAGES".

Locations:

- `action.yml:43`

### script-injection (severity: high)

Rule (b): the 'Install miniconda' step expands workflow-controlled data without quotes: `case ${RUNNER_OS}-${ARCH} in`. ARCH comes from steps.arch.outputs.arch and RUNNER_OS is inherited. Quote it: `case "${RUNNER_OS}-${ARCH}" in`.

Locations:

- `action.yml:74`

### script-injection (severity: high)

The 'Setup conda environment with python' step breaks both rules. Rule (a): `${{ inputs.default-packages }} \` is placed directly in the run: script. Rule (b): `${ENV_FILE_FLAG} \` is expanded without quotes, and ENV_FILE_FLAG is built from the ENV_FILE input (inputs.environment-file) as "--file ${ENV_FILE}". This line is not the exempt array-assignment form with a shellcheck directive. Pass the packages through an env: var, and build the flags as a properly quoted bash array.

Locations:

- `action.yml:153`
- `action.yml:151`

### github-env-injection (severity: high)

Case (e): the 'Update GitHub path to include miniconda install' step reads the inherited process env var PATH, which the calling workflow controls and the script does not set. It writes it to $GITHUB_ENV without the sanitization step: `echo "PATH=${MINICONDA_INSTALL_PATH}/bin:${PATH}"` >> "${GITHUB_ENV}". If the value contains a newline, it can inject extra env entries. Run it through `printf '%s' "$PATH" | tr -d '\n\r'` before the write.

Locations:

- `action.yml:104`

### unpinned-uses (severity: high)

Two composite steps in action.yml use a mutable tag instead of a full 40-character commit SHA: `uses: actions/cache@v3` (line 60) and `uses: actions/cache@v3` (line 119).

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

Moved inputs.default-packages into env DEFAULT_PACKAGES in the 'Get date' and 'Setup conda environment' steps. Upstream pasted the input straight into the script, so the shell honoured quotes in it; I split it into an array with the quote-aware xargs method, keeping the empty-value guard and the unmatched-quote check. The md5 checksum still comes from the same tokens joined by spaces, so cache keys stay the same. ENV_FILE_FLAG is now a bash array, (--file "$ENV_FILE"), so the file path stays one argument. I removed the empty CONDA_EXTRA_FLAGS variable because nothing used it. Quoted the case subject "${RUNNER_OS}-${ARCH}". The PATH value is now stripped of newlines and carriage returns before it's written to GITHUB_ENV. Pinned both actions/cache@v3 uses to 6f8efc29b200d32929f49075959781ed54ec270c # v3.

