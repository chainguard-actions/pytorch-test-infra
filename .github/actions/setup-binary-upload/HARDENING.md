<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-upload/v20261214-225716

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-upload/v20261214-225716** was hardened automatically. 2 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Set the artifact name' writes ARTIFACT_NAME to $GITHUB_ENV. The value is built from REPOSITORY, REF, PYTHON_VERSION, CU_VERSION and ARCH, which come from inputs.repository, inputs.ref, inputs.python-version, inputs.cuda-version and inputs.arch. None of these values are passed through the printf '%s' ... | tr -d '\n\r' cleanup before the write. A newline in any of them would let an attacker add extra environment variables to every later step. Offending line: echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}"

Locations:

- `action.yml:58`

### unpinned-uses (severity: high)

Composite action steps use tags instead of full 40-character commit SHAs: 'uses: actions/setup-python@v5' and 'uses: actions/checkout@v4'.

Locations:

- `action.yml:36`
- `action.yml:61`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, unpinned-uses

**Notes:**

Before writing ARTIFACT_NAME to $GITHUB_ENV, the value is now built in a variable and run through printf '%s' | tr -d '\n\r' to strip newlines and carriage returns. Pinned actions/setup-python to a26af69be951a213d495a4c3e4e4022e16d87065 (# v5) and actions/checkout to 11d5960a326750d5838078e36cf38b85af677262 (# v4). No tests were run.

### Iteration 2

**Fixes applied:** github-env-injection, script-injection

**Notes:**

Quoted the ${GITHUB_WORKSPACE} pip install path, and stripped newlines from BUILD_ENV_FILE with printf | tr -d '\n\r' before writing it to GITHUB_ENV.

