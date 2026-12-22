<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-builds/v20261221-213042

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-builds/v20261221-213042** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

These action references in action.yml point to a mutable tag, not a full commit SHA: 'uses: actions/checkout@v4' (line 55) and 'uses: conda-incubator/setup-miniconda@v3.1.1' (line 92).

Locations:

- `action.yml:55`
- `action.yml:92`

### script-injection (severity: high)

Rule (a): the 'Log Available Webhook Fields' step puts GitHub expressions straight into the run script: echo "${{ github.ref_name }}", echo "${{ github.event.ref }}", echo "${{ github.ref }}", echo "${{ github.base_ref }}". Use the GITHUB_REF_NAME, GITHUB_REF and GITHUB_BASE_REF env vars instead, as the lines just above already do.

Locations:

- `action.yml:71`

### script-injection (severity: high)

Rule (b): in the 'Setup conda environment for build' step, PYTHON_VERSION comes from inputs.python-version and is expanded without quotes in 'case $PYTHON_VERSION in'. The '# shellcheck disable=SC2153' directive on the line above does not make this exempt. Change it to 'case "$PYTHON_VERSION" in'.

Locations:

- `action.yml:153`

### github-env-injection (severity: high)

The 'Set artifact name' step writes ARTIFACT_NAME to $GITHUB_ENV without the printf '%s' | tr -d '\n\r' sanitization step. The value is built from workflow-controlled data: CU_VERSION and ARCH (from inputs), SHORT_PYTHON_VERSION (from inputs.python-version through sed, which leaves newlines in place), and REPOSITORY and REF. REPOSITORY and REF are not set in this step, so they come from the calling workflow's env. The line is: echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}". A value containing a newline could inject extra environment variables.

Locations:

- `action.yml:89`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection, github-env-injection

**Notes:**

Pinned actions/checkout (v4 -> 11d5960a...) and conda-incubator/setup-miniconda (v3.1.1 -> 505e6394...) by SHA, with the tag kept as a comment. In the 'Log Available Webhook Fields' step, moved the github.ref_name, github.event.ref, github.ref and github.base_ref expressions into env vars. Changed the case statement to quote "$PYTHON_VERSION". ARTIFACT_NAME is now built into a variable first, stripped of newlines with printf '%s' | tr -d '\n\r', and then written to GITHUB_ENV. Nothing was run or tested.

