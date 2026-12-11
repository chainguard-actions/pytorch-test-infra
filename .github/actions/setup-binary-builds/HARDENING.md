<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-builds/v20261211-003156

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-builds/v20261211-003156** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has `uses:` references that point to tags instead of full commit SHAs: `uses: actions/checkout@v4` (line 55) and `uses: conda-incubator/setup-miniconda@v3.1.1` (line 92).

Locations:

- `action.yml:55`
- `action.yml:92`

### script-injection (severity: high)

Rule (a): the 'Log Available Webhook Fields' step puts GitHub expressions straight into the run script: `echo "${{ github.ref_name }}"`, `echo "${{ github.event.ref }}"`, `echo "${{ github.ref }}"`, `echo "${{ github.base_ref }}"`. Branch and ref names can be set by an attacker and are substituted before the shell runs, so they can inject commands.

Locations:

- `action.yml:71`
- `action.yml:72`
- `action.yml:73`
- `action.yml:74`

### script-injection (severity: high)

Rule (b): the 'Setup conda environment for build' step expands the input-derived env var unquoted: `case $PYTHON_VERSION in`. PYTHON_VERSION comes from inputs.python-version and should be quoted as `case "$PYTHON_VERSION" in`.

Locations:

- `action.yml:153`

### github-env-injection (severity: high)

The 'Set artifact name' step writes `echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}"` without first running `printf '%s' ... | tr -d '\n\r'`. The values come from untrusted sources: CU_VERSION and ARCH are inputs, SHORT_PYTHON_VERSION is derived from inputs.python-version, and REPOSITORY and REF are not set in this step, so they are inherited from the calling workflow. A newline in any of them could inject extra environment variables.

Locations:

- `action.yml:89`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection, github-env-injection

**Notes:**

Pinned actions/checkout to 11d5960a… (v4) and conda-incubator/setup-miniconda to 505e6394… (v3.1.1). Moved the github.ref_name, event.ref, ref and base_ref expressions in the 'Log Available Webhook Fields' step into env vars. Quoted the case subject "$PYTHON_VERSION". In 'Set artifact name' the ARTIFACT_NAME value is now built first, then stripped of newlines with printf | tr -d '\n\r' before it is written to GITHUB_ENV. REPOSITORY and REF still come from the calling workflow's environment, as they did upstream.

