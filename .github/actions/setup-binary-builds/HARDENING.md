<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-builds/v20261130-235633

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-builds/v20261130-235633** was hardened automatically. 4 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Composite action steps use mutable tag refs instead of full 40-char commit SHAs: 'uses: actions/checkout@v4' and 'uses: conda-incubator/setup-miniconda@v3.1.1'.

Locations:

- `action.yml:55`
- `action.yml:92`

### script-injection (severity: high)

Rule (a): step 'Log Available Webhook Fields' puts GitHub expressions straight into the run script: echo "${{ github.ref_name }}", echo "${{ github.event.ref }}", echo "${{ github.ref }}", echo "${{ github.base_ref }}". An attacker can control branch and ref names, so these values can inject shell commands.

Locations:

- `action.yml:71`

### script-injection (severity: high)

Rule (b): step 'Setup conda environment for build' expands the workflow-controlled env var PYTHON_VERSION (from inputs.python-version) without quotes: 'case $PYTHON_VERSION in'. It should be 'case "$PYTHON_VERSION" in'.

Locations:

- `action.yml:153`

### github-env-injection (severity: high)

Step 'Set artifact name' writes untrusted values to $GITHUB_ENV without the printf '%s' ... | tr -d '\n\r' sanitization: echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}". CU_VERSION and ARCH come from inputs. SHORT_PYTHON_VERSION comes from inputs.python-version, and the sed call works line by line, so it does not remove newlines. REPOSITORY and REF are inherited process env vars that this step does not set. A newline in any of these values could inject extra environment variables.

Locations:

- `action.yml:89`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection, github-env-injection

**Notes:**

Pinned actions/checkout to the v4 commit (11d5960a…) and conda-incubator/setup-miniconda to the v3.1.1 commit (505e6394…), keeping the tag names as comments. In 'Log Available Webhook Fields', moved the four github.* expressions into env: and the script now echoes those variables instead. Added quotes in the case statement: case "$PYTHON_VERSION". 'Set artifact name' now builds ARTIFACT_NAME first, strips newlines with printf '%s' | tr -d '\n\r', and only then writes it to GITHUB_ENV. The step still reads REPOSITORY and REF from the inherited environment, as upstream did. Nothing was run or tested.

### Iteration 2

**Fixes applied:** github-env-injection, script-injection

**Notes:**

I fixed all three findings in action.yml. 1) In 'Generate file from pytorch_pkg_helpers', BUILD_ENV_FILE now goes through printf '%s' | tr -d '\n\r' before it is written to $GITHUB_ENV. 2) In 'Setup conda environment for build', CONDA_ENV gets the same newline-stripping before CONDA_ENV and CONDA_RUN are written to $GITHUB_ENV. 3) ${GITHUB_WORKSPACE}/test-infra/tools/pkg-helpers is now double-quoted in the pip install call. ${CONDA_RUN} stays unquoted on purpose so it still splits into separate words. None of this has been run. Separately, the 'Set artifact name' step uses REPOSITORY and REF, which its env: block doesn't set; it relies on the calling workflow setting them at job level. I left that as upstream has it.

