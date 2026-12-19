<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-builds/v20261219-021841

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-builds/v20261219-021841** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has `uses:` references pinned to tags, not commit SHAs: `uses: actions/checkout@v4` (line 55) and `uses: conda-incubator/setup-miniconda@v3.1.1` (line 92). Pin each one to a full 40-character commit SHA.

Locations:

- `action.yml:55`
- `action.yml:92`

### script-injection (severity: high)

Sub-rule (a): the 'Log Available Webhook Fields' step puts GitHub expressions straight into its run: script: `echo "${{ github.ref_name }}"`, `echo "${{ github.event.ref }}"`, `echo "${{ github.ref }}"`, `echo "${{ github.base_ref }}"`. Branch and tag names are attacker-controlled and are substituted into the script before bash parses it. Use the environment variables instead ($GITHUB_REF_NAME, $GITHUB_REF, $GITHUB_BASE_REF), or pass the values in through env: and quote them.

Locations:

- `action.yml:71`

### script-injection (severity: high)

Sub-rule (b): the 'Setup conda environment for build' step expands the input-derived env var unquoted in `case $PYTHON_VERSION in`. PYTHON_VERSION comes from `${{ inputs.python-version }}`. The `# shellcheck disable=SC2153` comment does not exempt it: the exemption only covers array assignments with SC2086/SC2206 disabled. Use `case "$PYTHON_VERSION" in`.

Locations:

- `action.yml:153`

### github-env-injection (severity: high)

The 'Set artifact name' step writes `ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}` to $GITHUB_ENV without the `printf '%s' ... | tr -d '\n\r'` sanitization step. CU_VERSION and ARCH come from inputs. SHORT_PYTHON_VERSION comes from inputs.python-version; its sed edit only rewrites lines that start with a version number, so other lines pass through unchanged. REPOSITORY and REF are inherited from the calling workflow's environment and are not set in this step. A value containing a newline can add arbitrary environment variables.

Locations:

- `action.yml:89`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection, github-env-injection

**Notes:**

I fixed all four findings in action.yml.

- **Pinned actions:** actions/checkout is now pinned to commit 11d5960a326750d5838078e36cf38b85af677262 (v4). conda-incubator/setup-miniconda is now pinned to commit 505e6394dae86d6a5c7fbb6e3fb8938e3e863830 (v3.1.1).
- **Log Available Webhook Fields step:** the four github.* expressions (ref_name, event.ref, ref, base_ref) now come in through env: variables and are echoed quoted, instead of being written straight into the script.
- **Setup conda environment for build step:** `case $PYTHON_VERSION` is now `case "$PYTHON_VERSION"`.
- **Set artifact name step:** the artifact name is built into a variable first, then passed through `printf '%s' ... | tr -d '\n\r'` before it is written to GITHUB_ENV.

Nothing has been run or re-scanned since the edits.

