<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-miniconda/v20261203-165915

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-miniconda/v20261203-165915** was hardened automatically. 7 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): an inputs.default-packages expression is placed straight into run: scripts. Line 43: `echo "default_packages_checksum=$(echo -n ${{ inputs.default-packages }} | md5sum ...)"`. Line 153: `${{ inputs.default-packages }} \` passed as arguments to `conda create`. A caller-supplied value with shell metacharacters runs as shell code. Fix: move the input into an env: variable. In the conda create step, the hardened list form is an array assignment such as `# shellcheck disable=SC2206` followed by `PKGS=(${DEFAULT_PACKAGES})`, then pass `"${PKGS[@]}"`.

Locations:

- `action.yml:43`
- `action.yml:153`

### script-injection (severity: high)

Rule (b): in the 'Install miniconda' step, the env var ARCH comes from steps.arch.outputs.arch and is expanded without quotes: `case ${RUNNER_OS}-${ARCH} in`. Quote it: `case "${RUNNER_OS}-${ARCH}" in`.

Locations:

- `action.yml:74`

### script-injection (severity: high)

Rule (b): in the 'Setup conda environment with python' step, ENV_FILE_FLAG holds the caller-controlled inputs.environment-file value (`ENV_FILE_FLAG="--file ${ENV_FILE}"`) and is expanded without quotes as `${ENV_FILE_FLAG} \` in the conda create command. This is not the exempt array-assignment form. Use an array (e.g. `ENV_FILE_ARGS=(--file "${ENV_FILE}")`) and expand it as `"${ENV_FILE_ARGS[@]}"`.

Locations:

- `action.yml:151`

### github-env-injection (severity: high)

In the 'Update GitHub path to include miniconda install' step, the inherited process env var PATH is written to $GITHUB_ENV without sanitizing it: `echo "PATH=${MINICONDA_INSTALL_PATH}/bin:${PATH}"` >> "${GITHUB_ENV}". The calling workflow sets PATH, and the script never computes it. Run `printf '%s' ... | tr -d '\n\r'` on the value before writing it.

Locations:

- `action.yml:104`

### unpinned-uses (severity: high)

Composite action steps use a tag instead of a full commit SHA: `uses: actions/cache@v3` (Setup miniconda cache) and `uses: actions/cache@v3` (Setup miniconda env cache). Pin both to a 40-character commit SHA.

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

All the changes are in hardened/action/action.yml. I haven't run the action, so none of this is tested on a runner.

1. **Pinned `actions/cache`:** both uses now point to commit 6f8efc29b200d32929f49075959781ed54ec270c (the v3 tag), with `# v3` kept as a comment.

2. **Moved `inputs.default-packages` out of the scripts:** it now goes through a `DEFAULT_PACKAGES` env var in both the 'Get date' step and the conda create step. Upstream pasted the value straight into the script, so the shell honoured quotes in it. To keep that behaviour I split the variable with the quote-aware xargs pattern (guarded so an empty value adds nothing, and it fails if a quote is left open). The result goes into a `PKGS` array, which is passed as `"${PKGS[@]}"`.
   - This is not the unquoted array assignment the finding suggested. That form treats quotes as plain text, unlike upstream.
   - One small difference from upstream: a `*` in a package spec (e.g. `python=3.9.*`) now always reaches conda as written, rather than being expanded as a file pattern first.
   - The checksum is now taken from `echo -n "${PKGS[@]}"`. For values without quotes this gives the same string as upstream, so existing cache keys stay valid.

3. **Replaced `ENV_FILE_FLAG` with an array:** it is now `ENV_FILE_ARGS=(--file "${ENV_FILE}")`, passed as `"${ENV_FILE_ARGS[@]}"`.

4. **Quoted the case expression:** the 'Install miniconda' step now has `case "${RUNNER_OS}-${ARCH}" in`.

5. **Stripped newlines from `PATH`:** the value is now passed through `printf '%s' ... | tr -d '\n\r'` before it is written to `$GITHUB_ENV`.

### Iteration 2

**Fixes applied:** github-env-injection

**Notes:**

In action.yml: the 'Update GitHub path' step now passes MINICONDA_INSTALL_PATH through printf '%s' | tr -d '\n\r' (SAFE_INSTALL_PATH) before writing it to GITHUB_PATH and to CONDA_EXE in GITHUB_ENV. The 'Clone the base conda environment' step now cleans CONDA_PREFIX and CONDA_RUNTIME the same way (SAFE_CONDA_PREFIX and SAFE_CONDA_RUNTIME) before writing CONDA_ENV, CONDA_PREFIX, CONDA_RUN and CONDA_INSTALL. The cleaning runs on variables already set by earlier lines, not on a command substitution nested inside another, so a failing 'which conda' still stops the step as it did before. Commands and values are otherwise unchanged. Nothing was run to test this.

