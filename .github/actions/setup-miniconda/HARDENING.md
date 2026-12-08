<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-miniconda/v20261208-132919

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-miniconda/v20261208-132919** was hardened automatically. 6 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): an expression is put straight into the 'Get date' run block: `echo "default_packages_checksum=$(echo -n ${{ inputs.default-packages }} | md5sum | awk '{print $1}' )" >> "${GITHUB_OUTPUT}"`. The input is substituted into the script before the shell parses it, so a crafted value can run commands. Fix: pass inputs.default-packages through an env: variable and use the double-quoted variable instead.

Locations:

- `action.yml:43`

### script-injection (severity: high)

Step 'Setup conda environment with python': two problems. (1) Rule (a): `${{ inputs.default-packages }} \` is put straight into the conda create command. (2) Rule (b): `${ENV_FILE_FLAG} \` is expanded without quotes. ENV_FILE_FLAG is built as "--file ${ENV_FILE}", and ENV_FILE comes from inputs.environment-file. This line is a command argument, not an array assignment with a shellcheck directive, so the exception doesn't apply. Fix: route default-packages through env:. Build the flags into a bash array (e.g. ENV_FILE_FLAG=(--file "$ENV_FILE")) and expand it as "${ENV_FILE_FLAG[@]}".

Locations:

- `action.yml:152`
- `action.yml:154`

### script-injection (severity: high)

Rule (b): in step 'Install miniconda', the `case` subject is not quoted: `case ${RUNNER_OS}-${ARCH} in`. ARCH comes from steps.arch.outputs.arch. Fix: quote it as `case "${RUNNER_OS}-${ARCH}" in`.

Locations:

- `action.yml:74`

### unpinned-uses (severity: high)

The composite action uses actions by version tag instead of a full commit SHA: `uses: actions/cache@v3` on line 60 ('Setup miniconda cache') and line 120 ('Setup miniconda env cache'). Fix: pin both to a full 40-character commit SHA.

Locations:

- `action.yml:60`
- `action.yml:120`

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

**Fixes applied:** script-injection, unpinned-uses, static-inline-injection

**Notes:**

Moved inputs.default-packages into env: in 'Get date' (now hashed as quoted "$DEFAULT_PACKAGES") and in the conda env setup step. That step splits it into an array with the quote-aware xargs method, because upstream pasted the input straight into the script. ENV_FILE_FLAG is now a bash array, expanded as "${ENV_FILE_FLAG[@]}". I removed CONDA_EXTRA_FLAGS because it was always empty, so the command is unchanged. The case subject is now quoted. Both actions/cache@v3 uses are pinned to 6f8efc29b200d32929f49075959781ed54ec270c. Nothing was run. Side effect: the hash in 'Get date' can now differ from upstream when the input has extra whitespace, which changes the cache key and causes a one-time cache miss. It's harmless.

### Iteration 2

**Fixes applied:** github-env-injection

**Notes:**

In the 'Update GitHub path to include miniconda install' step of action.yml, newlines and carriage returns are now stripped from the inherited PATH (printf '%s' "$PATH" | tr -d '\n\r') before it is written to GITHUB_ENV. The rest of the action is unchanged. I haven't run the action to test this. The edited step behaves the same for any PATH that has no newline in it.

