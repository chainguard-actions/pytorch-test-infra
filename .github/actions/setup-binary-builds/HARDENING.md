<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-builds/v20261223-191820

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-builds/v20261223-191820** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml uses actions by mutable tag instead of a full 40-character commit SHA: 'uses: actions/checkout@v4' and 'uses: conda-incubator/setup-miniconda@v3.1.1'.

Locations:

- `action.yml:55`
- `action.yml:92`

### script-injection (severity: high)

Rule (a): the 'Log Available Webhook Fields' step puts GitHub expressions straight into the run: script: echo "${{ github.ref_name }}", echo "${{ github.event.ref }}", echo "${{ github.ref }}", echo "${{ github.base_ref }}". Ref names can be controlled by an attacker, and the expression is substituted before the shell parses the script, so the surrounding double quotes do not protect it. Fix: use the env vars that already exist ($GITHUB_REF_NAME, $GITHUB_REF, $GITHUB_BASE_REF) in double quotes, or pass the values through env:.

Locations:

- `action.yml:71`

### script-injection (severity: high)

Rule (b): in the 'Setup conda environment for build' step, the env var PYTHON_VERSION (from inputs.python-version) is expanded without quotes: 'case $PYTHON_VERSION in'. The shellcheck disable=SC2153 directive above it does not exempt this. Fix: write 'case "$PYTHON_VERSION" in'.

Locations:

- `action.yml:153`

### github-env-injection (severity: high)

The 'Set artifact name' step writes 'echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}"'. The values come from inputs.python-version, inputs.cuda-version and inputs.arch, plus REPOSITORY and REF, which the step does not set and so inherits from the calling workflow. There is no printf '%s' ... | tr -d '\n\r' step before the write, so a newline in any of these values can inject extra environment variables.

Locations:

- `action.yml:89`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection, github-env-injection

**Notes:**

Pinned actions/checkout to 11d5960a... (v4) and conda-incubator/setup-miniconda to 505e6394... (v3.1.1). Moved the github.ref_name, github.event.ref, github.ref and github.base_ref expressions in the 'Log Available Webhook Fields' step into env vars. Quoted $PYTHON_VERSION in the case statement. Before ARTIFACT_NAME is written to GITHUB_ENV, the value now goes through printf '%s' | tr -d '\n\r' to strip newlines. REPOSITORY and REF are still inherited from the environment, as upstream had them.

