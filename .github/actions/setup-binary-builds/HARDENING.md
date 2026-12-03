<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-builds/v20261203-022143

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-builds/v20261203-022143** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): GitHub expressions are inserted directly into the run: script of the 'Log Available Webhook Fields' step: `echo "${{ github.ref_name }}"`, `echo "${{ github.event.ref }}"`, `echo "${{ github.ref }}"`, `echo "${{ github.base_ref }}"`. A branch or tag name that contains shell syntax (for example `$(...)` or backticks) is run by the shell. The same step already echoes the safe env vars $GITHUB_REF_NAME, $GITHUB_REF and $GITHUB_BASE_REF, so these four lines should be removed.

Locations:

- `action.yml:71`
- `action.yml:72`
- `action.yml:73`
- `action.yml:74`

### script-injection (severity: high)

Rule (b): In the 'Setup conda environment for build' step, `case $PYTHON_VERSION in` expands PYTHON_VERSION (set from inputs.python-version) without double quotes. Change it to `case "$PYTHON_VERSION" in`.

Locations:

- `action.yml:153`

### github-env-injection (severity: high)

The 'Set artifact name' step runs `echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}"`. The step does not set REPOSITORY or REF itself, so their values come from the calling workflow. CU_VERSION and ARCH come from inputs, and SHORT_PYTHON_VERSION comes from inputs.python-version. None of these values goes through `printf '%s' ... | tr -d '\n\r'` before the write, so a value containing a newline can add extra environment variables.

Locations:

- `action.yml:89`

### unpinned-uses (severity: medium)

Actions are referenced by tag instead of a full 40-character commit SHA: `uses: actions/checkout@v4` (line 55) and `uses: conda-incubator/setup-miniconda@v3.1.1` (line 92).

Locations:

- `action.yml:55`
- `action.yml:92`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection, github-env-injection, unpinned-uses

**Notes:**

Moved the four github.* context expressions in the 'Log Available Webhook Fields' step into env vars (CTX_*), so the logging output stays the same without injection. Quoted $PYTHON_VERSION in the case statement. ARTIFACT_NAME is now built into a variable and stripped of newlines with printf|tr -d '\n\r' before being written to GITHUB_ENV. Like upstream, set -u still stops the step if REPOSITORY or REF is unset. Pinned actions/checkout@v4 to 11d5960a326750d5838078e36cf38b85af677262 and conda-incubator/setup-miniconda@v3.1.1 to 505e6394dae86d6a5c7fbb6e3fb8938e3e863830.

