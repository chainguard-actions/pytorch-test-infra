<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-miniconda/v20261221-213042

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-miniconda/v20261221-213042** was hardened automatically. 7 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the 'Get date' step puts an expression straight into the run script: `echo "default_packages_checksum=$(echo -n ${{ inputs.default-packages }} | md5sum | awk '{print $1}' )" >> "${GITHUB_OUTPUT}"`. The input is substituted into the script before bash parses it, so a caller can inject shell commands through default-packages. Fix: pass the input in through env: and quote it.

Locations:

- `action.yml:43`

### script-injection (severity: high)

Rule (b): the 'Install miniconda' step uses `case ${RUNNER_OS}-${ARCH} in` with ARCH unquoted. ARCH comes from steps.arch.outputs.arch, which is workflow-controlled. Fix: `case "${RUNNER_OS}-${ARCH}" in`.

Locations:

- `action.yml:74`

### script-injection (severity: high)

The 'Setup conda environment with python' step breaks the rules in two places. Rule (a): `${{ inputs.default-packages }} \` puts an expression directly into the conda create command (line 153). Rule (b): `${ENV_FILE_FLAG} \` expands unquoted (line 151). That variable is built from inputs.environment-file (`ENV_FILE_FLAG="--file ${ENV_FILE}"`), and the line is not an array assignment with a shellcheck disable directive. Fix: move default-packages into env:, build a bash array with a shellcheck SC2206 directive for the package list, and pass the env file as separate quoted arguments (`--file "$ENV_FILE"`).

Locations:

- `action.yml:153`
- `action.yml:151`

### github-env-injection (severity: high)

Case (e): the 'Update GitHub path to include miniconda install' step forwards the inherited PATH variable to GITHUB_ENV without stripping newlines: `echo "PATH=${MINICONDA_INSTALL_PATH}/bin:${PATH}"` inside `{ ... } >> "${GITHUB_ENV}"`. In a composite action PATH comes from the calling workflow, so a value containing a newline can add arbitrary env entries. Fix: run `printf '%s' ... | tr -d '\n\r'` on the value before writing it.

Locations:

- `action.yml:104`

### unpinned-uses (severity: high)

Two composite steps use a version tag instead of a full commit SHA: `uses: actions/cache@v3` at line 60 (Setup miniconda cache) and `uses: actions/cache@v3` at line 119 (Setup miniconda env cache). Fix: pin both to a 40-character commit SHA.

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

All the fixes are in action.yml. I haven't run the action to test them.

- **Pinned versions:** both actions/cache@v3 steps now point to commit 6f8efc29b200d32929f49075959781ed54ec270c, with a # v3 comment.
- **Get date step:** inputs.default-packages is now passed in through env:. The package list is split into an array using xargs, which respects quotes, then joined with single spaces. That should give the same checksum as before.
- **Install miniconda step:** the case value is now quoted.
- **Update GitHub path step:** newlines are removed from the PATH value before it goes to GITHUB_ENV, and $GITHUB_PATH is now quoted.
- **Setup conda environment step:** the env file is passed as separate quoted arguments (--file "$ENV_FILE"). default-packages comes in through env: and is split into an array the same way. I removed CONDA_EXTRA_FLAGS, which was always empty.

The finding suggested an unquoted array assignment marked with a shellcheck SC2206 comment. I used the xargs split instead. Upstream put the input straight into the script, so the shell treated quotes in it as quotes, and xargs keeps that. An unquoted split would treat them as ordinary characters. One difference from upstream: characters like `>` in a package spec (e.g. numpy>=1.0) are now passed to conda as plain text. Before, the shell would have read them as a redirect.

### Iteration 2

**Fixes applied:** github-env-injection

**Notes:**

Fixed both github-env-injection findings in action.yml. Every value written to $GITHUB_PATH or $GITHUB_ENV now goes through printf '%s' | tr -d '\n\r' first.

- 'Update GitHub path to include miniconda install': the miniconda bin path written to GITHUB_PATH and the CONDA_EXE value are now cleaned before being written. Previously only the PATH= value was.
- 'Clone the base conda environment and update GitHub env': CONDA_PREFIX and CONDA_RUNTIME are cleaned once, and the cleaned copies are used for CONDA_ENV, CONDA_PREFIX, CONDA_RUN and CONDA_INSTALL.

The values come from RUNNER_TEMP, GITHUB_RUN_ID and `which conda`, which never contain newlines on a normal runner, so the action should behave exactly as before. The commands that run earlier in each step still use the original variables. Nothing was run or tested to confirm this.

