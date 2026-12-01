<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-builds/v20261130-221525

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-builds/v20261130-221525** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml references actions by mutable tags instead of 40-char commit SHAs: 'uses: actions/checkout@v4' (line 55) and 'uses: conda-incubator/setup-miniconda@v3.1.1' (line 92).

Locations:

- `action.yml:55`
- `action.yml:92`

### script-injection (severity: high)

Rule (a): the 'Log Available Webhook Fields' step puts GitHub expressions straight into the run script: echo "${{ github.ref_name }}", echo "${{ github.event.ref }}", echo "${{ github.ref }}", echo "${{ github.base_ref }}". Branch and ref names can be controlled by an attacker, so these can inject shell commands. Use the existing $GITHUB_REF_NAME/$GITHUB_REF/$GITHUB_BASE_REF env vars, or pass the values through env:, and quote them.

Locations:

- `action.yml:71`

### script-injection (severity: high)

Rule (b): in the 'Setup conda environment for build' step, 'case $PYTHON_VERSION in' expands PYTHON_VERSION without quotes. PYTHON_VERSION comes from inputs.python-version. Change it to 'case "$PYTHON_VERSION" in'.

Locations:

- `action.yml:153`

### github-env-injection (severity: high)

The 'Set artifact name' step writes 'ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}' to $GITHUB_ENV without sanitizing it first. CU_VERSION, ARCH and PYTHON_VERSION (which SHORT_PYTHON_VERSION is derived from) come from inputs.*. REPOSITORY and REF are env vars inherited from the calling workflow. A newline in any of them could inject extra environment variables. Run each value through printf '%s' ... | tr -d '\n\r' before the write.

Locations:

- `action.yml:89`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection, github-env-injection

**Notes:**

Pinned actions/checkout@v4 -> 11d5960a326750d5838078e36cf38b85af677262 and conda-incubator/setup-miniconda@v3.1.1 -> 505e6394dae86d6a5c7fbb6e3fb8938e3e863830 (tags kept as comments). Moved github.ref_name/event.ref/ref/base_ref into env vars in the 'Log Available Webhook Fields' step. Quoted $PYTHON_VERSION in the case statement. ARTIFACT_NAME is now built into a variable and sanitized with printf '%s' | tr -d '\n\r' before being written to GITHUB_ENV.

