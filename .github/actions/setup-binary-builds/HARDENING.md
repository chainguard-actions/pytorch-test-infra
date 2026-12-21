<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-builds/v20261218-182821

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-builds/v20261218-182821** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has `uses:` references pinned to tags, not commit SHAs: `uses: actions/checkout@v4` and `uses: conda-incubator/setup-miniconda@v3.1.1`. Pin each one to a full 40-character commit SHA.

Locations:

- `action.yml:55`
- `action.yml:92`

### script-injection (severity: high)

Rule (a): the 'Log Available Webhook Fields' step puts GitHub expressions straight into the run: script, for example `echo "${{ github.ref_name }}"`, `echo "${{ github.event.ref }}"`, `echo "${{ github.ref }}"` and `echo "${{ github.base_ref }}"`. Branch and ref names can be chosen by an attacker, so these values can inject shell commands. Use the env vars instead ($GITHUB_REF_NAME, $GITHUB_REF, $GITHUB_BASE_REF).

Locations:

- `action.yml:71`

### script-injection (severity: high)

Rule (b): the 'Setup conda environment for build' step uses `case $PYTHON_VERSION in` without quotes. PYTHON_VERSION comes from inputs.python-version. The shellcheck directive above it only disables SC2153, and this is not an array assignment, so the exemption does not apply. Use `case "$PYTHON_VERSION" in`.

Locations:

- `action.yml:153`

### github-env-injection (severity: high)

The 'Set artifact name' step writes `echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}"` with no `printf '%s' ... | tr -d '\n\r'` step first. CU_VERSION and ARCH come from inputs. SHORT_PYTHON_VERSION comes from inputs.python-version, and the sed call does not remove newlines. REPOSITORY and REF are env vars inherited from the calling workflow. A value containing a newline can add arbitrary variables to GITHUB_ENV.

Locations:

- `action.yml:89`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection, github-env-injection

**Notes:**

Fixed all four findings in action.yml:
- Pinned actions/checkout to 11d5960a326750d5838078e36cf38b85af677262 (v4) and conda-incubator/setup-miniconda to 505e6394dae86d6a5c7fbb6e3fb8938e3e863830 (v3.1.1). Both SHAs came from lookup_action_sha.
- In the 'Log Available Webhook Fields' step, moved the github.ref_name, github.event.ref, github.ref and github.base_ref expressions out of the script and into the step's env: block. The script reads them as quoted variables and prints the same output as before.
- Quoted `case "$PYTHON_VERSION" in`.
- ARTIFACT_NAME now has newlines and carriage returns removed with printf '%s' | tr -d '\n\r' before it is written to GITHUB_ENV. The value is built as before, then stored in its own variable before cleaning, so a failure in an earlier command still stops the step under errexit.

