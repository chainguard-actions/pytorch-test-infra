<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-miniconda/v20261218-031306

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-miniconda/v20261218-031306** was hardened automatically. 7 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the 'Get date' step puts an expression straight into the run script: `echo "default_packages_checksum=$(echo -n ${{ inputs.default-packages }} | md5sum | awk '{print $1}' )" >> "${GITHUB_OUTPUT}"`. A caller-supplied default-packages value containing $(...) or ; runs as a shell command. Fix: pass the input through env (DEFAULT_PACKAGES) and use "$DEFAULT_PACKAGES".

Locations:

- `action.yml:42`

### script-injection (severity: high)

Rule (a): the 'Setup conda environment with python' step puts `${{ inputs.default-packages }} \` straight into the conda create command. Rule (b): `${ENV_FILE_FLAG} \` (built from inputs.environment-file through ENV_FILE) is expanded without quotes. Fix: pass default-packages through env. Build both lists as bash arrays (for example a pkgs array split with a shellcheck SC2206 directive, and flags=(--file "$ENV_FILE")) and expand them as "${arr[@]}".

Locations:

- `action.yml:152`
- `action.yml:150`

### script-injection (severity: high)

Rule (b): the 'Install miniconda' step expands ARCH without quotes in `case ${RUNNER_OS}-${ARCH} in`. ARCH comes from steps.arch.outputs.arch. Fix: quote it as `case "${RUNNER_OS}-${ARCH}" in`.

Locations:

- `action.yml:73`

### github-env-injection (severity: high)

The 'Update GitHub path to include miniconda install' step writes the inherited PATH variable to $GITHUB_ENV without stripping newlines: `echo "PATH=${MINICONDA_INSTALL_PATH}/bin:${PATH}"` inside `{ ... } >> "${GITHUB_ENV}"`. The calling workflow controls PATH. A value containing a newline can add arbitrary environment variables. Fix: strip newlines first with `safe=$(printf '%s' "$PATH" | tr -d '\n\r')` and write $safe.

Locations:

- `action.yml:103`

### unpinned-uses (severity: high)

Two composite steps use mutable tags instead of commit SHAs: `uses: actions/cache@v3` (Setup miniconda cache) and `uses: actions/cache@v3` (Setup miniconda env cache). Pin each to a full 40-character commit SHA.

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

All the findings are fixed, in hardened/action/action.yml only. Nothing has been run or tested.

- **default-packages input:** both steps that used it ('Get date' and 'Setup conda environment') now read it from an env var, DEFAULT_PACKAGES, instead of having it pasted into the script. Upstream pasted the value straight into the shell command, so the shell honoured quotes in it. To keep that behaviour, the value is split into a `pkgs` array in a way that respects quotes, then passed as `"${pkgs[@]}"`. A value with an unmatched quote now makes the step fail instead of being silently cut short.
- **Cache checksum:** it is now worked out from the split packages joined with single spaces. For the default value it comes out exactly as before. It only changes if someone passes extra spaces between packages, which just means one cache miss.
- **Environment file flag:** the old `${ENV_FILE_FLAG}` string is now an array, `(--file "$ENV_FILE")`, so a file path containing spaces stays one argument.
- **Install miniconda step:** the `case` subject is now quoted: `"${RUNNER_OS}-${ARCH}"`.
- **PATH written to $GITHUB_ENV:** newlines and carriage returns are removed before it is written.
- **Pinned actions:** both `actions/cache@v3` steps are pinned to `6f8efc29b200d32929f49075959781ed54ec270c # v3`.

