<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-builds/v20261214-225716

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-builds/v20261214-225716** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the 'Log Available Webhook Fields' step puts GitHub expressions straight into the run: script, e.g. echo "${{ github.ref_name }}", echo "${{ github.event.ref }}", echo "${{ github.ref }}" and echo "${{ github.base_ref }}". The values are substituted into the script text before bash parses it. Use the existing GITHUB_REF_NAME, GITHUB_REF and GITHUB_BASE_REF env vars (quoted) instead.

Locations:

- `action.yml:71`
- `action.yml:72`
- `action.yml:73`
- `action.yml:74`

### script-injection (severity: high)

Rule (b): in the 'Setup conda environment for build' step, PYTHON_VERSION (set from inputs.python-version) is expanded unquoted in 'case $PYTHON_VERSION in'. Quote it: case "$PYTHON_VERSION" in.

Locations:

- `action.yml:153`

### github-env-injection (severity: high)

The 'Set artifact name' step writes echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}". CU_VERSION and ARCH come from inputs. SHORT_PYTHON_VERSION comes from inputs.python-version, and sed works line by line, so it does not remove newlines. REPOSITORY and REF are inherited from the calling workflow's environment. None of these values go through printf '%s' ... | tr -d '\n\r' before the write, so a value containing a newline can add arbitrary entries to GITHUB_ENV.

Locations:

- `action.yml:89`

### unpinned-uses (severity: high)

Composite action steps reference actions by mutable tag instead of a full commit SHA: 'uses: actions/checkout@v4' (line 55) and 'uses: conda-incubator/setup-miniconda@v3.1.1' (line 92).

Locations:

- `action.yml:55`
- `action.yml:92`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection, github-env-injection, unpinned-uses

**Notes:**

Moved github.ref_name/event.ref/ref/base_ref expressions in 'Log Available Webhook Fields' into step env vars, referenced quoted. Quoted $PYTHON_VERSION in case statement. ARTIFACT_NAME value now built into a variable, newlines/CRs stripped via printf|tr before writing to GITHUB_ENV. Pinned actions/checkout@v4 to 11d5960a326750d5838078e36cf38b85af677262 and conda-incubator/setup-miniconda@v3.1.1 to 505e6394dae86d6a5c7fbb6e3fb8938e3e863830.

