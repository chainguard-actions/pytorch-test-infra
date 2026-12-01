<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-builds/v20261130-201607

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-builds/v20261130-201607** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Two composite steps pull in actions by a version tag rather than a full 40-character commit SHA: 'uses: actions/checkout@v4' (line 55) and 'uses: conda-incubator/setup-miniconda@v3.1.1' (line 92).

Locations:

- `action.yml:55`
- `action.yml:92`

### script-injection (severity: high)

Rule (a): the 'Log Available Webhook Fields' step puts expressions straight into its run: script: echo "${{ github.ref_name }}", echo "${{ github.event.ref }}", echo "${{ github.ref }}", echo "${{ github.base_ref }}". Ref names can be controlled by an attacker. Pass these values through env: variables and quote them.

Locations:

- `action.yml:71`
- `action.yml:72`
- `action.yml:73`
- `action.yml:74`

### script-injection (severity: high)

Rule (b): the 'Setup conda environment for build' step expands the workflow-controlled env var PYTHON_VERSION (from inputs.python-version) without quotes: 'case $PYTHON_VERSION in'. It should be 'case "$PYTHON_VERSION" in'.

Locations:

- `action.yml:153`

### github-env-injection (severity: high)

The 'Set artifact name' step writes 'echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}"' without the sanitization step (printf '%s' ... | tr -d '\n\r'). CU_VERSION and ARCH come from inputs, SHORT_PYTHON_VERSION comes from inputs.python-version, and REPOSITORY and REF are env vars inherited from the calling workflow. A newline in any of them lets a caller inject extra environment variables.

Locations:

- `action.yml:89`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection, github-env-injection

**Notes:**

Pinned actions/checkout (v4) and conda-incubator/setup-miniconda (v3.1.1) to full commit SHAs. Moved the github.ref_name, event.ref, ref and base_ref expressions in the 'Log Available Webhook Fields' step into env vars. Quoted $PYTHON_VERSION in the case statement. ARTIFACT_NAME now has \n and \r removed with printf | tr before it is written to GITHUB_ENV.

