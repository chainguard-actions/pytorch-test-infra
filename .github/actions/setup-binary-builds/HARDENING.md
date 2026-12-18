<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-builds/v20261218-031306

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-builds/v20261218-031306** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Two composite steps reference actions by a mutable tag instead of a full 40-character commit SHA: 'uses: actions/checkout@v4' (line 55) and 'uses: conda-incubator/setup-miniconda@v3.1.1' (line 92).

Locations:

- `action.yml:55`
- `action.yml:92`

### script-injection (severity: high)

Rule (a) violation in the 'Log Available Webhook Fields' step. GitHub expressions are pasted straight into the run: script: echo "${{ github.ref_name }}", echo "${{ github.event.ref }}", echo "${{ github.ref }}" and echo "${{ github.base_ref }}". Branch and ref names can be chosen by an attacker, and the text is substituted before the shell parses the script. Use the env vars already read in that step ($GITHUB_REF_NAME, $GITHUB_REF, $GITHUB_BASE_REF) or pass the values through env:.

Locations:

- `action.yml:71`

### script-injection (severity: high)

Rule (b) violation in the 'Setup conda environment for build' step. The variable PYTHON_VERSION comes from inputs.python-version but is used unquoted: 'case $PYTHON_VERSION in'. Quote it as 'case "$PYTHON_VERSION" in'. The shellcheck SC2153 directive on the line above does not exempt it, because this is not an array assignment.

Locations:

- `action.yml:153`

### github-env-injection (severity: high)

The 'Set artifact name' step writes 'echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}"' without stripping newlines first. CU_VERSION and ARCH come from inputs, SHORT_PYTHON_VERSION comes from inputs.python-version, and REPOSITORY and REF are not set in this step, so their values come from the calling workflow's environment. A value containing a newline could inject extra environment variables. Strip newlines from each value with printf '%s' ... | tr -d '\n\r' before writing.

Locations:

- `action.yml:89`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection, github-env-injection

**Notes:**

All four findings are fixed in action.yml. I only read the file back, I didn't run the action.

- **unpinned-uses:** pinned actions/checkout to 11d5960a326750d5838078e36cf38b85af677262 (# v4) and conda-incubator/setup-miniconda to 505e6394dae86d6a5c7fbb6e3fb8938e3e863830 (# v3.1.1). I resolved both SHAs with lookup_action_sha.
- **script-injection, 'Log Available Webhook Fields':** github.ref_name, github.event.ref, github.ref and github.base_ref now go through the step's env: block (GH_REF_NAME, GH_EVENT_REF, GH_REF, GH_BASE_REF). The script echoes them as quoted shell variables.
- **script-injection, 'Setup conda environment for build':** changed `case $PYTHON_VERSION in` to `case "$PYTHON_VERSION" in`.
- **github-env-injection, 'Set artifact name':** the full artifact name is now built in a shell variable, then `printf '%s' ... | tr -d '\n\r'` strips newlines before it is written to GITHUB_ENV. As upstream does, REPOSITORY and REF still come from the calling workflow's environment, because the step doesn't set them itself.

