<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-builds/v20261217-001248

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-builds/v20261217-001248** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

These uses: refs point to tags instead of full commit SHAs: 'uses: actions/checkout@v4' and 'uses: conda-incubator/setup-miniconda@v3.1.1'.

Locations:

- `action.yml:55`
- `action.yml:92`

### script-injection (severity: high)

Rule (a): the 'Log Available Webhook Fields' step puts GitHub expressions straight into the run: script, e.g. 'echo "${{ github.ref_name }}"', 'echo "${{ github.event.ref }}"', 'echo "${{ github.ref }}"' and 'echo "${{ github.base_ref }}"'. Branch and ref names can be set by an attacker, so a crafted name could run shell commands.

Locations:

- `action.yml:71`

### script-injection (severity: high)

Rule (b): in the 'Setup conda environment for build' step, the env var PYTHON_VERSION comes from inputs.python-version but is expanded unquoted: 'case $PYTHON_VERSION in'. It should be quoted as "$PYTHON_VERSION".

Locations:

- `action.yml:152`

### github-env-injection (severity: high)

The 'Set artifact name' step writes 'echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}"' without running the values through printf '%s' ... | tr -d '\n\r' first. REPOSITORY and REF are inherited from the calling workflow (this step does not set them). CU_VERSION and ARCH come from inputs, and SHORT_PYTHON_VERSION is derived from inputs.python-version. A newline in any of these values could add extra variables to GITHUB_ENV.

Locations:

- `action.yml:89`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection, github-env-injection

**Notes:**

Pinned actions/checkout@v4 (11d5960a…) and conda-incubator/setup-miniconda@v3.1.1 (505e6394…) to commit SHAs. Moved github.ref_name/event.ref/ref/base_ref expressions into env vars in the 'Log Available Webhook Fields' step. Quoted $PYTHON_VERSION in the case statement. In 'Set artifact name', the ARTIFACT_NAME value is now sanitized with printf '%s' | tr -d '\n\r' before writing to GITHUB_ENV.

