<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-builds/v20261130-212134

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-builds/v20261130-212134** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml uses action references pinned to tags, not commit SHAs: 'uses: actions/checkout@v4' (line 55) and 'uses: conda-incubator/setup-miniconda@v3.1.1' (line 92). Pin each one to a full 40-character commit SHA.

Locations:

- `action.yml:55`
- `action.yml:92`

### script-injection (severity: high)

Rule (a): the 'Log Available Webhook Fields' step puts GitHub expressions straight into the run: script: echo "${{ github.ref_name }}", echo "${{ github.event.ref }}", echo "${{ github.ref }}", echo "${{ github.base_ref }}". Branch and ref names can be controlled by an attacker. Use the GITHUB_REF_NAME, GITHUB_REF and GITHUB_BASE_REF env vars instead, or pass the values through env:.

Locations:

- `action.yml:71`

### script-injection (severity: high)

Rule (b): in the 'Setup conda environment for build' step, the input-derived env var PYTHON_VERSION (from inputs.python-version) is expanded without quotes: 'case $PYTHON_VERSION in'. The '# shellcheck disable=SC2153' comment does not exempt it, because this is not an array assignment. It should be 'case "$PYTHON_VERSION" in'.

Locations:

- `action.yml:154`

### github-env-injection (severity: high)

The 'Set artifact name' step writes workflow-controlled values to $GITHUB_ENV without the printf '%s' ... | tr -d '\n\r' sanitization step: echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}". CU_VERSION and ARCH come from inputs. SHORT_PYTHON_VERSION comes from inputs.python-version. REPOSITORY and REF are env vars inherited from the calling workflow, not set in this step. Strip newlines from each value before the write.

Locations:

- `action.yml:89`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection, github-env-injection

**Notes:**

Pinned actions/checkout to 11d5960a326750d5838078e36cf38b85af677262 (v4) and conda-incubator/setup-miniconda to 505e6394dae86d6a5c7fbb6e3fb8938e3e863830 (v3.1.1). The 'Log Available Webhook Fields' step now gets github.ref_name, event.ref, ref and base_ref through env: and echoes them as quoted variables. Quoted $PYTHON_VERSION in the case statement. ARTIFACT_NAME is now built first, then run through printf '%s' | tr -d '\n\r' to strip newlines, then written to GITHUB_ENV. The command substitution sits in a plain assignment, so a failure still stops the step under errexit and pipefail. I haven't run the action to test these changes.

