<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-builds/v20261201-041850

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-builds/v20261201-041850** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Two action references in action.yml point to a version tag instead of a full 40-character commit SHA, so the code they run can change without notice: `uses: actions/checkout@v4` (line 55) and `uses: conda-incubator/setup-miniconda@v3.1.1` (line 92). Pin both to a commit SHA.

Locations:

- `action.yml:55`
- `action.yml:92`

### script-injection (severity: high)

Rule (a): in the 'Log Available Webhook Fields' step, GitHub expressions are pasted straight into the run: script, so the shell parses whatever they contain. The lines are `echo "${{ github.ref_name }}"`, `echo "${{ github.event.ref }}"`, `echo "${{ github.ref }}"` and `echo "${{ github.base_ref }}"`. github.ref_name and github.base_ref can be set by whoever opens a PR or pushes a branch. Pass these values in through an env: block and expand them double-quoted.

Locations:

- `action.yml:71`

### script-injection (severity: high)

Rule (b): in the 'Setup conda environment for build' step, `case $PYTHON_VERSION in` expands the env var unquoted. PYTHON_VERSION comes from inputs.python-version, which the calling workflow controls. Quote it: `case "$PYTHON_VERSION" in`.

Locations:

- `action.yml:153`

### github-env-injection (severity: high)

The 'Set artifact name' step writes `echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}"` without stripping newlines first. CU_VERSION, ARCH and PYTHON_VERSION (which SHORT_PYTHON_VERSION is built from) come from inputs. REPOSITORY and REF are not set in this step, so their values come from the calling workflow's environment. A value containing a newline can add arbitrary variables to GITHUB_ENV. Before the write, clean each value with `printf '%s' ... | tr -d '\n\r'`.

Locations:

- `action.yml:89`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection, github-env-injection

**Notes:**

Pinned actions/checkout@v4 to 11d5960a326750d5838078e36cf38b85af677262 and setup-miniconda@v3.1.1 to 505e6394dae86d6a5c7fbb6e3fb8938e3e863830. Moved the github.ref_name/event.ref/ref/base_ref expressions in the 'Log Available Webhook Fields' step into env vars. Quoted the case subject "$PYTHON_VERSION". In 'Set artifact name', each component (REPOSITORY, REF, SHORT_PYTHON_VERSION, CU_VERSION, ARCH) is now passed through printf '%s' | tr -d '\n\r' before the GITHUB_ENV write. REPOSITORY and REF still come from the caller's environment, and set -u still fails if they are unset, same as upstream.

