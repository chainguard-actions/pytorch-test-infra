<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-miniconda/v20261210-213405

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-miniconda/v20261210-213405** was hardened automatically. 8 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the 'Get date' step puts an input expression straight into the run script: `echo "default_packages_checksum=$(echo -n ${{ inputs.default-packages }} | md5sum | awk '{print $1}' )" >> "${GITHUB_OUTPUT}"`. The expression is substituted into the script text before bash runs it, so a crafted input can inject shell commands.

Locations:

- `action.yml:42`

### script-injection (severity: high)

Rule (a): the 'Setup conda environment with python' step puts `${{ inputs.default-packages }}` straight into the conda create command line. Rule (b): `${ENV_FILE_FLAG}` (line 150) holds the workflow-controlled ENV_FILE input and is expanded without quotes.

Locations:

- `action.yml:152`
- `action.yml:150`

### script-injection (severity: high)

Rule (b): the 'Install miniconda' step uses `case ${RUNNER_OS}-${ARCH} in` without quotes. ARCH comes from steps.arch.outputs.arch, which is workflow-controllable data, and the check requires case words to be double-quoted.

Locations:

- `action.yml:73`

### github-env-injection (severity: high)

The 'Update GitHub path' step writes the inherited process env var PATH to $GITHUB_ENV (`echo "PATH=${MINICONDA_INSTALL_PATH}/bin:${PATH}"`) without first running `printf '%s' ... | tr -d '\n\r'`. The calling workflow controls PATH, so a value containing a newline could inject extra environment variables.

Locations:

- `action.yml:103`

### github-env-injection (severity: high)

The 'Clone the base conda environment' step writes CONDA_ENV, CONDA_PREFIX, CONDA_RUN and CONDA_INSTALL to $GITHUB_ENV without the `printf '%s' ... | tr -d '\n\r'` step. These values are built from inherited env vars (RUNNER_TEMP, GITHUB_RUN_ID) and from `which conda`, which depends on the inherited PATH, rather than from literals computed in the script.

Locations:

- `action.yml:199`
- `action.yml:201`
- `action.yml:202`
- `action.yml:203`

### unpinned-uses (severity: high)

Two composite steps reference actions by tag instead of a full commit SHA: `uses: actions/cache@v3` (Setup miniconda cache) and `uses: actions/cache@v3` (Setup miniconda env cache).

Locations:

- `action.yml:59`
- `action.yml:118`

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

I fixed all findings in action.yml. I didn't run the action afterwards.

- **Unpinned actions:** both actions/cache@v3 steps are now pinned to the commit 6f8efc29b200d32929f49075959781ed54ec270c, with a '# v3' comment.
- **default-packages input:** it no longer goes straight into the script. In the 'Get date' and 'Setup conda environment' steps it is now passed in through env: as DEFAULT_PACKAGES. It is a list of packages, so it is split into a bash array with the quote-aware xargs method. That splits it the same way upstream did when the text was pasted into the script. The checksum still runs `echo -n` on the space-joined packages, so the cache keys don't change.
- **Environment-file flag:** ENV_FILE_FLAG is now an array, `(--file "$ENV_FILE")`, so the file path stays one quoted argument.
- **Unused variable:** I removed CONDA_EXTRA_FLAGS, which was always empty and was passed unquoted.
- **case statement:** the case word is now double-quoted: `"${RUNNER_OS}-${ARCH}"`.
- **Values written to GITHUB_ENV and GITHUB_PATH:** in the 'Update GitHub path' and 'Clone the base conda environment' steps, newlines and carriage returns are now stripped with `printf '%s' ... | tr -d '\n\r'` before writing. This covers PATH, the miniconda install path, CONDA_PREFIX and the conda location. I also quoted $GITHUB_PATH where it was unquoted.

