<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-miniconda/v20261130-201607

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-miniconda/v20261130-201607** was hardened automatically. 7 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the 'Get date' step puts an input expression straight into the run script: `echo "default_packages_checksum=$(echo -n ${{ inputs.default-packages }} | md5sum | awk '{print $1}' )" >> "${GITHUB_OUTPUT}"`. The template is filled in before bash parses the script, so shell metacharacters in the input run as commands.

Locations:

- `action.yml:43`

### script-injection (severity: high)

Rule (b): the 'Install miniconda' step expands the step output ARCH (from steps.arch.outputs.arch) without quotes in a case statement: `case ${RUNNER_OS}-${ARCH} in`. It should be `case "${RUNNER_OS}-${ARCH}" in`.

Locations:

- `action.yml:74`

### script-injection (severity: high)

The 'Setup conda environment with python' step breaks the rule twice. Rule (a): `${{ inputs.default-packages }} \` is placed directly into the conda create command (line 153). Rule (b): `${ENV_FILE_FLAG} \` (line 151) expands without quotes, and its value comes from the input environment-file (`ENV_FILE_FLAG="--file ${ENV_FILE}"`). This is a plain command argument, not an array assignment with a shellcheck directive, so the exception does not apply.

Locations:

- `action.yml:153`
- `action.yml:151`

### unpinned-uses (severity: high)

Two composite steps use a tag instead of a full commit SHA: `uses: actions/cache@v3` (Setup miniconda cache, line 60) and `uses: actions/cache@v3` (Setup miniconda env cache, line 119).

Locations:

- `action.yml:60`
- `action.yml:119`

### github-env-injection (severity: high)

The 'Update GitHub path to include miniconda install' step writes the inherited PATH variable to $GITHUB_ENV without sanitizing it first: `echo "PATH=${MINICONDA_INSTALL_PATH}/bin:${PATH}"` inside `{ ... } >> "${GITHUB_ENV}"`. In a composite action, PATH comes from the calling workflow, and there is no `printf '%s' ... | tr -d '\n\r'` step to strip newlines before the write.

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

I fixed every finding in hardened/action/action.yml. Nothing was run or tested here.

- **default-packages input:** both steps that used it ('Get date' and 'Setup conda environment') now read it from a DEFAULT_PACKAGES variable in the step's env: block. The value is split into an array the way upstream's shell split it, quotes included. The checksum still feeds the same space-joined text to md5sum, so cache keys should not change. A value with an unmatched quote now fails the step instead of being run as shell code.
- **environment-file flag:** it is now an array (--file "$ENV_FILE"), so each part stays a separate argument. I also turned CONDA_EXTRA_FLAGS, which is always empty, into an empty array.
- **Architecture check:** the case statement now quotes "${RUNNER_OS}-${ARCH}".
- **actions/cache:** both uses are pinned to 6f8efc29b200d32929f49075959781ed54ec270c # v3.
- **PATH written to GITHUB_ENV:** newlines are now stripped from the inherited PATH before it is written. I also quoted $GITHUB_PATH, which wasn't in the findings.

