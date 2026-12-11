<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-builds/v20261210-213405

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-builds/v20261210-213405** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml refers to actions by mutable tags instead of 40-character commit SHAs: 'uses: actions/checkout@v4' and 'uses: conda-incubator/setup-miniconda@v3.1.1'.

Locations:

- `action.yml:54`
- `action.yml:86`

### script-injection (severity: high)

Rule (a): the 'Log Available Webhook Fields' step puts GitHub expressions straight into the run script: echo "${{ github.ref_name }}", echo "${{ github.event.ref }}", echo "${{ github.ref }}", echo "${{ github.base_ref }}". Pass them in through env: variables and quote them when expanded.

Locations:

- `action.yml:69`

### script-injection (severity: high)

Rule (b): in the 'Setup conda environment for build' step, the env var PYTHON_VERSION (set from inputs.python-version) is expanded without quotes in a case statement: 'case $PYTHON_VERSION in'. Change it to 'case "$PYTHON_VERSION" in'.

Locations:

- `action.yml:133`

### github-env-injection (severity: high)

The 'Set artifact name' step writes values the workflow controls to $GITHUB_ENV without sanitizing them first: echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}". CU_VERSION and ARCH come from inputs. SHORT_PYTHON_VERSION comes from inputs.python-version through sed, which works line by line, so newlines survive. REPOSITORY and REF are env vars inherited from the calling workflow and are not set in this step. None of these go through printf '%s' ... | tr -d '\n\r', so a newline in any of them can inject extra environment variables.

Locations:

- `action.yml:84`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection, github-env-injection

**Notes:**

Pinned actions/checkout to 11d5960a326750d5838078e36cf38b85af677262 (v4) and conda-incubator/setup-miniconda to 505e6394dae86d6a5c7fbb6e3fb8938e3e863830 (v3.1.1). The 'Log Available Webhook Fields' step now reads github.ref_name, github.event.ref, github.ref and github.base_ref from env: variables, quoted where they are used. Quoted the case subject (case "$PYTHON_VERSION" in). The 'Set artifact name' step still builds ARTIFACT_NAME the same way, but now removes newlines with printf '%s' | tr -d '\n\r' before writing it to GITHUB_ENV. The step runs with set -euxo pipefail, so a failure in the sanitizing pipeline still stops it. Nothing has been run or tested; these changes were only edited in action.yml.

