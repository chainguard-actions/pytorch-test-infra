<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-builds/v20261215-021312

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-builds/v20261215-021312** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the 'Log Available Webhook Fields' step puts GitHub expressions straight into the run script: echo "${{ github.ref_name }}", echo "${{ github.event.ref }}", echo "${{ github.ref }}", echo "${{ github.base_ref }}". Ref and branch names can be controlled by an attacker, and the template is substituted before the shell parses the script. The step already echoes the matching env vars ($GITHUB_REF_NAME and others), so these lines should be removed.

Locations:

- `action.yml:71`
- `action.yml:72`
- `action.yml:73`
- `action.yml:74`

### script-injection (severity: high)

Rule (b): in the 'Setup conda environment for build' step, PYTHON_VERSION comes from inputs.python-version and is expanded unquoted in 'case $PYTHON_VERSION in'. It should be quoted: case "$PYTHON_VERSION" in.

Locations:

- `action.yml:153`

### github-env-injection (severity: high)

The 'Set artifact name' step writes workflow-controlled values to $GITHUB_ENV without the printf '%s' ... | tr -d '\n\r' sanitization: echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}". CU_VERSION and ARCH come from inputs. SHORT_PYTHON_VERSION is derived from inputs.python-version, and the sed call does not remove newlines. REPOSITORY and REF are not set in this step, so they come from whatever env the calling workflow provides. A value containing a newline could inject extra environment variables.

Locations:

- `action.yml:89`

### unpinned-uses (severity: high)

These composite action steps reference actions by mutable tags instead of 40-character commit SHAs: 'uses: actions/checkout@v4' (line 55) and 'uses: conda-incubator/setup-miniconda@v3.1.1' (line 92).

Locations:

- `action.yml:55`
- `action.yml:92`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection, github-env-injection, unpinned-uses

**Notes:**

Moved the github.ref_name, github.event.ref, github.ref and github.base_ref expressions in the 'Log Available Webhook Fields' step into env vars. Quoted $PYTHON_VERSION in the case statement. The ARTIFACT_NAME value is now built first and passed through printf '%s' | tr -d '\n\r' before it is written to GITHUB_ENV. Pinned actions/checkout@v4 to 11d5960a326750d5838078e36cf38b85af677262 and conda-incubator/setup-miniconda@v3.1.1 to 505e6394dae86d6a5c7fbb6e3fb8938e3e863830.

