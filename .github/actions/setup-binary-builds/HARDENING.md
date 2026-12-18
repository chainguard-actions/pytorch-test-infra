<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-builds/v20261215-213929

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-builds/v20261215-213929** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml references actions by mutable tag instead of a full 40-char commit SHA: 'uses: actions/checkout@v4' and 'uses: conda-incubator/setup-miniconda@v3.1.1'.

Locations:

- `action.yml:55`
- `action.yml:92`

### script-injection (severity: high)

Rule (a): the 'Log Available Webhook Fields' step puts GitHub expressions straight into the run script: echo "${{ github.ref_name }}", echo "${{ github.event.ref }}", echo "${{ github.ref }}", echo "${{ github.base_ref }}". A crafted ref or branch name could break out of the quotes and run commands. Fix: pass these through env vars (or use the GITHUB_REF_NAME / GITHUB_REF / GITHUB_BASE_REF variables the step already echoes).

Locations:

- `action.yml:71`

### script-injection (severity: high)

Rule (b): in the 'Setup conda environment for build' step, PYTHON_VERSION comes from inputs.python-version but is expanded without quotes: 'case $PYTHON_VERSION in'. The '# shellcheck disable=SC2153' directive there doesn't exempt it. It should be 'case "$PYTHON_VERSION" in'.

Locations:

- `action.yml:153`

### github-env-injection (severity: high)

The 'Set artifact name' step writes values from inputs (PYTHON_VERSION via SHORT_PYTHON_VERSION, CU_VERSION, ARCH) and env vars inherited from the calling workflow (REPOSITORY, REF) to $GITHUB_ENV without stripping newlines first: echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}". A value containing a newline could add extra environment variables. Fix: run the value through printf '%s' ... | tr -d '\n\r' before writing it.

Locations:

- `action.yml:89`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection, github-env-injection

**Notes:**

All four findings are fixed in action.yml. Nothing was run or tested after the changes.

- **Unpinned actions:** actions/checkout is now pinned to commit 11d5960a326750d5838078e36cf38b85af677262 (v4), and conda-incubator/setup-miniconda to 505e6394dae86d6a5c7fbb6e3fb8938e3e863830 (v3.1.1). The tag names stay as comments.
- **Script injection, 'Log Available Webhook Fields' step:** github.ref_name, github.event.ref, github.ref and github.base_ref now go through the step's env block (GH_REF_NAME, GH_EVENT_REF, GH_REF, GH_BASE_REF) and are echoed as quoted shell variables.
- **Script injection, 'Setup conda environment for build' step:** the case statement now quotes the variable: `case "$PYTHON_VERSION" in`.
- **Environment-file injection, 'Set artifact name' step:** the artifact name is built in a variable first, has newlines and carriage returns removed with `printf '%s' | tr -d '\n\r'`, and is then written to $GITHUB_ENV. If the build fails, the error stops the step as before rather than being hidden.

