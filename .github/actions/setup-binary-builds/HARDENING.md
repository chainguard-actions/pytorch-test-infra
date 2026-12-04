<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-builds/v20261203-165915

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-builds/v20261203-165915** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml pins actions to tags instead of full commit SHAs: 'uses: actions/checkout@v4' and 'uses: conda-incubator/setup-miniconda@v3.1.1'.

Locations:

- `action.yml:55`
- `action.yml:92`

### script-injection (severity: high)

Rule (a): the 'Log Available Webhook Fields' step puts GitHub expressions straight into the run: script: echo "${{ github.ref_name }}", echo "${{ github.event.ref }}", echo "${{ github.ref }}", echo "${{ github.base_ref }}". Ref names can contain shell metacharacters that run once the template is substituted. Use the env vars instead ($GITHUB_REF_NAME, $GITHUB_REF, $GITHUB_BASE_REF), or pass the values through env:.

Locations:

- `action.yml:71`

### script-injection (severity: high)

Rule (b): in the 'Setup conda environment for build' step, PYTHON_VERSION comes from inputs.python-version but is expanded unquoted: 'case $PYTHON_VERSION in'. It should be quoted: case "$PYTHON_VERSION" in.

Locations:

- `action.yml:152`

### github-env-injection (severity: high)

The 'Set artifact name' step writes 'echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}"'. These values come from untrusted sources: inputs.python-version, inputs.cuda-version and inputs.arch via env, and REPOSITORY/REF inherited from the calling workflow. None of them go through printf '%s' | tr -d '\n\r' first, so a newline in any of them could inject extra environment variables.

Locations:

- `action.yml:89`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection, github-env-injection

**Notes:**

Pinned actions/checkout to 11d5960a… (v4) and conda-incubator/setup-miniconda to 505e6394… (v3.1.1). Moved the github.ref_name, github.event.ref, github.ref and github.base_ref expressions in 'Log Available Webhook Fields' into the step's env: block and replaced them with quoted shell variables. Quoted $PYTHON_VERSION in the case statement. In 'Set artifact name', the value is now built first and run through printf '%s' | tr -d '\n\r' before it is written to GITHUB_ENV. That step runs with pipefail, so a failing command still stops it.

