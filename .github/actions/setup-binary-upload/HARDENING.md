<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-upload/v20261221-213042

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-upload/v20261221-213042** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml references actions by mutable tag instead of a full 40-character commit SHA: 'uses: actions/setup-python@v5' (line 36) and 'uses: actions/checkout@v4' (line 63).

Locations:

- `action.yml:36`
- `action.yml:63`

### github-env-injection (severity: high)

Step 'Set the artifact name' writes values that come from inputs (REPOSITORY, REF, PYTHON_VERSION via SHORT_PYTHON_VERSION, CU_VERSION, ARCH) to $GITHUB_ENV without stripping newlines first: echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}". If any of these values contains a newline, the caller can inject extra environment variables (for example LD_PRELOAD or PATH). Build the value, pass it through printf '%s' ... | tr -d '\n\r', then write it.

Locations:

- `action.yml:60`

### script-injection (severity: high)

Rule (b): in step 'Generate env variables from pytorch_pkg_helpers', an environment variable inherited from the runner is expanded without quotes: 'python -m pip install ${GITHUB_WORKSPACE}/test-infra/tools/pkg-helpers'. Quote it as "${GITHUB_WORKSPACE}/test-infra/tools/pkg-helpers".

Locations:

- `action.yml:81`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection, script-injection

**Notes:**

Pinned actions/setup-python to a26af69be951a213d495a4c3e4e4022e16d87065 (v5) and actions/checkout to 11d5960a326750d5838078e36cf38b85af677262 (v4). ARTIFACT_NAME is now built into a variable first, run through printf '%s' | tr -d '\n\r' to strip newlines, and then written to GITHUB_ENV. Added quotes around the GITHUB_WORKSPACE path in the pip install command. Nothing was run to test these changes.

