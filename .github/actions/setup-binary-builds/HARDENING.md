<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-builds/v20261208-194157

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-builds/v20261208-194157** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the 'Log Available Webhook Fields' step puts GitHub expressions straight into the run: script: echo "${{ github.ref_name }}", echo "${{ github.event.ref }}", echo "${{ github.ref }}", echo "${{ github.base_ref }}". Ref names can be controlled by an attacker (for example, a branch name containing $(...)), and the shell runs them. Fix: use the matching env vars instead (GITHUB_REF_NAME, GITHUB_REF, GITHUB_BASE_REF), or pass the values in through env: and quote them.

Locations:

- `action.yml:71`

### script-injection (severity: high)

Rule (b): the 'Setup conda environment for build' step expands PYTHON_VERSION (set from inputs.python-version) without quotes: `case $PYTHON_VERSION in`. The '# shellcheck disable=SC2153' directive does not exempt it: this is not an array assignment and the directive is not SC2086/SC2206. Fix: quote it as `case "$PYTHON_VERSION" in`.

Locations:

- `action.yml:153`

### github-env-injection (severity: high)

The 'Set artifact name' step writes values the workflow controls to $GITHUB_ENV without the printf '%s' ... | tr -d '\n\r' sanitization: `echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}"`. CU_VERSION and ARCH come from inputs, SHORT_PYTHON_VERSION comes from inputs.python-version (sed works line by line, so newlines survive), and REPOSITORY and REF are env vars inherited from the calling workflow. A newline in any of them can inject extra environment variables.

Locations:

- `action.yml:89`

### unpinned-uses (severity: high)

Two uses: references in action.yml point to mutable tags instead of a 40-character commit SHA: `uses: actions/checkout@v4` (line 55) and `uses: conda-incubator/setup-miniconda@v3.1.1` (line 92).

Locations:

- `action.yml:55`
- `action.yml:92`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection, github-env-injection, unpinned-uses

**Notes:**

Moved the github.ref_name, event.ref, ref and base_ref expressions into env: in the 'Log Available Webhook Fields' step. Quoted $PYTHON_VERSION in the case statement. ARTIFACT_NAME now has newlines stripped with printf '%s' | tr -d '\n\r' before it is written to GITHUB_ENV. REPOSITORY and REF still come from the caller's env, as in upstream. Pinned actions/checkout@v4 to 11d5960a326750d5838078e36cf38b85af677262 and conda-incubator/setup-miniconda@v3.1.1 to 505e6394dae86d6a5c7fbb6e3fb8938e3e863830.

