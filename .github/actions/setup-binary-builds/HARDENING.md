<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-builds/v20261201-180602

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-builds/v20261201-180602** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml references actions by mutable tags instead of 40-char commit SHAs: 'uses: actions/checkout@v4' (line 55) and 'uses: conda-incubator/setup-miniconda@v3.1.1' (line 93).

Locations:

- `action.yml:55`
- `action.yml:93`

### script-injection (severity: high)

Rule (a): the 'Log Available Webhook Fields' step puts GitHub expressions straight into the run: script: echo "${{ github.ref_name }}", echo "${{ github.event.ref }}", echo "${{ github.ref }}", echo "${{ github.base_ref }}". Branch and tag names can be chosen by an attacker, and these values are substituted into the script before the shell parses it. Move them into env: variables (or use the existing $GITHUB_REF_NAME / $GITHUB_REF / $GITHUB_BASE_REF variables) and double-quote them.

Locations:

- `action.yml:71`

### script-injection (severity: high)

Rule (b): the 'Setup conda environment for build' step expands the workflow-controlled PYTHON_VERSION (from inputs.python-version) unquoted in a case statement: 'case $PYTHON_VERSION in'. Quote it as 'case "$PYTHON_VERSION" in'.

Locations:

- `action.yml:154`

### github-env-injection (severity: high)

The 'Set artifact name' step writes untrusted values to $GITHUB_ENV without sanitising them first: echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}". CU_VERSION, ARCH and PYTHON_VERSION come from inputs.*. REPOSITORY and REF are inherited from the calling workflow's environment. None of them goes through printf '%s' ... | tr -d '\n\r', so a value containing a newline can inject extra environment variables.

Locations:

- `action.yml:90`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection, github-env-injection

**Notes:**

I fixed all four findings in action.yml.
- unpinned-uses: actions/checkout is now pinned to 11d5960a326750d5838078e36cf38b85af677262 (v4) and conda-incubator/setup-miniconda to 505e6394dae86d6a5c7fbb6e3fb8938e3e863830 (v3.1.1). I got both commit IDs from lookup_action_sha.
- script-injection: in the 'Log Available Webhook Fields' step, the four github.* expressions now go through env: variables, and the script echoes those variables in double quotes. I also quoted the case statement as case "$PYTHON_VERSION" in.
- github-env-injection: the step now builds ARTIFACT_NAME in a variable, strips newlines with printf '%s' | tr -d '\n\r', and only then writes it to GITHUB_ENV.
I haven't run the action or a new analysis pass to confirm these changes.

