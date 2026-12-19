<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-upload/v20261219-021841

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-upload/v20261219-021841** was hardened automatically. 2 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

The 'Set the artifact name' step builds ARTIFACT_NAME from REPOSITORY, REF, PYTHON_VERSION (via SHORT_PYTHON_VERSION), CU_VERSION and ARCH. All of these come from inputs.* through env:. The value is written to $GITHUB_ENV without stripping newlines first (no printf '%s' ... | tr -d '\n\r'): echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}". An input that contains a newline can add arbitrary environment variables (for example LD_PRELOAD or PATH changes) to later steps.

Locations:

- `action.yml:58`

### unpinned-uses (severity: high)

Two composite action steps reference actions by a mutable tag instead of a full 40-character commit SHA: 'uses: actions/setup-python@v5' (line 36) and 'uses: actions/checkout@v4' (line 61).

Locations:

- `action.yml:36`
- `action.yml:61`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, unpinned-uses

**Notes:**

I fixed both findings in hardened/action/action.yml. Nothing was run to test the changes.

1. github-env-injection: the 'Set the artifact name' step now builds the artifact name into a variable first. It then removes newline and carriage-return characters with printf '%s' ... | tr -d '\n\r' before writing ARTIFACT_NAME to $GITHUB_ENV. A newline in one of the inputs can no longer add extra environment variables for later steps. The name itself is built exactly as before, and the step still stops on errors (set -ex).

2. unpinned-uses: I looked up the commit SHAs for the two tags and pinned to them, keeping the tag as a comment: actions/setup-python@a26af69be951a213d495a4c3e4e4022e16d87065 # v5 and actions/checkout@11d5960a326750d5838078e36cf38b85af677262 # v4.

### Iteration 2

**Fixes applied:** script-injection, github-env-injection

**Notes:**

Quoted the ${GITHUB_WORKSPACE} path in pip install. BUILD_ENV_FILE is now passed through printf '%s' | tr -d '\n\r' before it is written to GITHUB_ENV.

