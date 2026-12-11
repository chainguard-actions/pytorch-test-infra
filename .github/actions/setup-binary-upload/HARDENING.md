<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-upload/v20261211-003156

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-upload/v20261211-003156** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml uses actions by mutable tag instead of a full 40-character commit SHA: 'uses: actions/setup-python@v5' (line 36) and 'uses: actions/checkout@v4' (line 61).

Locations:

- `action.yml:36`
- `action.yml:61`

### github-env-injection (severity: high)

Step 'Set the artifact name' writes values built from workflow inputs (REPOSITORY, REF, CU_VERSION, ARCH from inputs.*, and SHORT_PYTHON_VERSION derived from inputs.python-version) to $GITHUB_ENV with no sanitization: echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}". The pattern substitution only replaces '/' characters. A newline in any input could inject extra environment variables, such as LD_PRELOAD or BASH_ENV. Sanitize the assembled value with printf '%s' ... | tr -d '\n\r' before writing it.

Locations:

- `action.yml:58`

### github-env-injection (severity: high)

Step 'Generate env variables from pytorch_pkg_helpers' writes BUILD_ENV_FILE to $GITHUB_ENV without sanitization: echo "BUILD_ENV_FILE=${BUILD_ENV_FILE}" >> "${GITHUB_ENV}". BUILD_ENV_FILE is built from the inherited process env vars RUNNER_TEMP and GITHUB_RUN_ID, which this run script reads rather than sets. The check counts those as workflow-controlled in a composite action. The risk is lower than in the first finding because the runner normally sets these vars. Still, the value should go through printf '%s' "$BUILD_ENV_FILE" | tr -d '\n\r' before the write.

Locations:

- `action.yml:85`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned actions/setup-python@v5 to a26af69be951a213d495a4c3e4e4022e16d87065 and actions/checkout@v4 to 11d5960a326750d5838078e36cf38b85af677262. Both values written to $GITHUB_ENV (ARTIFACT_NAME and BUILD_ENV_FILE) are now assembled first and then passed through printf '%s' | tr -d '\n\r' before the write.

