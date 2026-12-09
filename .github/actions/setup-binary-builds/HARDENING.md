<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-builds/v20261208-223425

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-builds/v20261208-223425** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the 'Log Available Webhook Fields' step puts GitHub expressions straight into the run: script: echo "${{ github.ref_name }}", echo "${{ github.event.ref }}", echo "${{ github.ref }}", echo "${{ github.base_ref }}". Branch and ref names can contain attacker-controlled shell syntax. Use the env vars instead ($GITHUB_REF_NAME, $GITHUB_REF, $GITHUB_BASE_REF, or an env: mapping).

Locations:

- `action.yml:71`

### script-injection (severity: high)

Rule (b): in the 'Setup conda environment for build' step, PYTHON_VERSION comes from inputs.python-version but is expanded unquoted in `case $PYTHON_VERSION in`. Quote it: `case "$PYTHON_VERSION" in`.

Locations:

- `action.yml:153`

### github-env-injection (severity: high)

The 'Set artifact name' step writes `echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}"`. These values come from inputs (python-version, cuda-version, arch) and from REPOSITORY/REF, which are inherited from the calling workflow's environment. None of them is passed through `printf '%s' ... | tr -d '\n\r'` before the write, so a newline in any of them could inject extra environment variables.

Locations:

- `action.yml:89`

### unpinned-uses (severity: high)

Some action references use mutable tags instead of a full commit SHA: `uses: actions/checkout@v4` (line 55) and `uses: conda-incubator/setup-miniconda@v3.1.1` (line 92).

Locations:

- `action.yml:55`
- `action.yml:92`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection, github-env-injection, unpinned-uses

**Notes:**

All four findings are fixed in action.yml. I haven't run the action to test the changes.

- **Log Available Webhook Fields step:** the github.ref_name, github.event.ref, github.ref and github.base_ref expressions now go through the step's env: block (GH_REF_NAME, GH_EVENT_REF, GH_REF, GH_BASE_REF). The script reads them as quoted variables, so it prints the same values as before.
- **Setup conda environment for build step:** `case $PYTHON_VERSION in` is now `case "$PYTHON_VERSION" in`. The matching behaves the same.
- **Set artifact name step:** the ARTIFACT_NAME value is built first, then run through `printf '%s' ... | tr -d '\n\r'` before it is written to GITHUB_ENV. REPOSITORY and REF still come from the calling workflow's environment, as upstream had it.
- **Unpinned actions:** actions/checkout is now pinned to 11d5960a326750d5838078e36cf38b85af677262 (v4) and conda-incubator/setup-miniconda to 505e6394dae86d6a5c7fbb6e3fb8938e3e863830 (v3.1.1). The tag is kept as a comment after each pin.

