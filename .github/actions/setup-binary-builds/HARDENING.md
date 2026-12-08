<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-builds/v20261208-132919

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-builds/v20261208-132919** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the 'Log Available Webhook Fields' step puts GitHub expressions straight into the run: script, where the shell sees them as code. The lines are: echo "${{ github.ref_name }}", echo "${{ github.event.ref }}", echo "${{ github.ref }}" and echo "${{ github.base_ref }}". A ref name such as a branch name is attacker-controlled and can carry shell metacharacters. Fix: pass these values in through env: and expand them as quoted variables, or reuse the GITHUB_REF_NAME, GITHUB_REF and GITHUB_BASE_REF variables the step already prints.

Locations:

- `action.yml:70`
- `action.yml:71`
- `action.yml:72`
- `action.yml:73`

### script-injection (severity: high)

Rule (b): in the 'Setup conda environment for build' step, `case $PYTHON_VERSION in` expands the variable without quotes. PYTHON_VERSION comes from inputs.python-version. The '# shellcheck disable=SC2153' comment above it does not make this line exempt, because the exemption only covers array assignments with SC2086/SC2206 directives. Fix: quote it as `case "$PYTHON_VERSION" in`.

Locations:

- `action.yml:152`

### github-env-injection (severity: high)

The 'Set artifact name' step writes workflow-controlled values to $GITHUB_ENV without first removing newlines: echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}". CU_VERSION and ARCH come from inputs, SHORT_PYTHON_VERSION is derived from inputs.python-version through sed, and REPOSITORY and REF are env vars inherited from the calling workflow (this step does not set them). A value containing a newline could add arbitrary variables to the job environment. Fix: run each value through printf '%s' ... | tr -d '\n\r' before writing it.

Locations:

- `action.yml:88`

### unpinned-uses (severity: high)

Two composite steps in action.yml reference actions by tag rather than by full commit SHA: 'uses: actions/checkout@v4' and 'uses: conda-incubator/setup-miniconda@v3.1.1'. Fix: pin each one to a 40-character commit SHA.

Locations:

- `action.yml:54`
- `action.yml:91`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection, github-env-injection, unpinned-uses

**Notes:**

Moved the github.ref_name, github.event.ref, github.ref and github.base_ref expressions in 'Log Available Webhook Fields' into env vars (GH_REF_NAME, GH_EVENT_REF, GH_REF, GH_BASE_REF) and echo them as quoted variables. Quoted $PYTHON_VERSION in the case statement. In 'Set artifact name', the ARTIFACT_NAME value is now passed through printf '%s' | tr -d '\n\r' before it is written to GITHUB_ENV. The value is still built from the same parts as before. Pinned actions/checkout@v4 to 11d5960a326750d5838078e36cf38b85af677262 and conda-incubator/setup-miniconda@v3.1.1 to 505e6394dae86d6a5c7fbb6e3fb8938e3e863830, keeping the tag as a trailing comment. All changes are in action.yml. They have not been run or tested.

