<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-miniconda/v20261201-041850

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-miniconda/v20261201-041850** was hardened automatically. 7 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the 'Get date' step puts an expression directly into run: `echo "default_packages_checksum=$(echo -n ${{ inputs.default-packages }} | md5sum | awk '{print $1}' )" >> "${GITHUB_OUTPUT}"`. The input is substituted into the script text, so a crafted value can run arbitrary shell commands. Move it into env: and quote it as "$DEFAULT_PACKAGES".

Locations:

- `action.yml:43`

### script-injection (severity: high)

Rule (a): the 'Setup conda environment with python' step puts `${{ inputs.default-packages }}` directly into the run: script as an argument to `conda create`. Rule (b) also fails in this step: `${ENV_FILE_FLAG} \` (line 151) is expanded unquoted, and its value contains the workflow-controlled ENV_FILE input (ENV_FILE_FLAG="--file ${ENV_FILE}"). The line is not an array assignment with a shellcheck directive, so the exemption does not apply.

Locations:

- `action.yml:153`
- `action.yml:151`

### script-injection (severity: high)

Rule (b): the 'Install miniconda' step uses `case ${RUNNER_OS}-${ARCH} in` with unquoted expansions. ARCH comes from steps.arch.outputs.arch, which is workflow-controllable data. It should be `case "${RUNNER_OS}-${ARCH}" in`.

Locations:

- `action.yml:74`

### github-env-injection (severity: high)

The 'Update GitHub path to include miniconda install' step writes the inherited process env var PATH to $GITHUB_ENV (`echo "PATH=${MINICONDA_INSTALL_PATH}/bin:${PATH}"` >> "${GITHUB_ENV}") without first applying printf '%s' ... | tr -d '\n\r'. The calling workflow can set PATH, so the action is forwarding a workflow-controlled value into the special environment file without removing newlines.

Locations:

- `action.yml:104`

### unpinned-uses (severity: high)

Two actions are referenced by a mutable tag instead of a 40-character commit SHA: `uses: actions/cache@v3` (Setup miniconda cache) and `uses: actions/cache@v3` (Setup miniconda env cache).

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

Moved inputs.default-packages into env (DEFAULT_PACKAGES) in both the 'Get date' and 'Setup conda environment' steps. Upstream pasted the input straight into the script, so I split it the same quote-aware way, using the guarded xargs/NUL read loop. The checksum is computed with echo -n "${pkgs[@]}", so the cache key stays the same as upstream's. conda create now gets "${DEFAULT_PKGS[@]}". ENV_FILE_FLAG is now a bash array, (--file "$ENV_FILE"). I removed CONDA_EXTRA_FLAGS because it was always empty, so behaviour doesn't change. Added quotes to the case "${RUNNER_OS}-${ARCH}". The PATH value written to GITHUB_ENV now has newlines stripped with printf | tr -d '\n\r'. Pinned both actions/cache@v3 uses to 6f8efc29b200d32929f49075959781ed54ec270c # v3.

