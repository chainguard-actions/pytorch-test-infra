<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-upload/v20261217-001248

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-upload/v20261217-001248** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml uses actions by mutable tag instead of a full commit SHA: 'uses: actions/setup-python@v5' (line 36) and 'uses: actions/checkout@v4' (line 61).

Locations:

- `action.yml:36`
- `action.yml:61`

### github-env-injection (severity: high)

Step 'Set the artifact name' writes a value built from untrusted inputs (inputs.repository, inputs.ref, inputs.python-version, inputs.cuda-version, inputs.arch, passed in through env vars) to $GITHUB_ENV without stripping newlines first: echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}". A newline in any of these inputs would add extra environment variables. Fix: pass the value through printf '%s' ... | tr -d '\n\r' before writing it.

Locations:

- `action.yml:58`

### github-env-injection (severity: high)

Step 'Generate env variables from pytorch_pkg_helpers' writes BUILD_ENV_FILE to $GITHUB_ENV. Its value comes from inherited process env vars (RUNNER_TEMP, GITHUB_RUN_ID) that the script does not set itself, and it is not sanitized: echo "BUILD_ENV_FILE=${BUILD_ENV_FILE}" >> "${GITHUB_ENV}". Under this check's rule for composite actions, inherited env vars count as workflow-controlled, so newlines must be stripped (printf '%s' | tr -d '\n\r') before the write. In practice the risk is low, because the runner sets these variables.

Locations:

- `action.yml:85`

### script-injection (severity: high)

Rule (b): an env var is expanded without quotes in step 'Generate env variables from pytorch_pkg_helpers': 'python -m pip install ${GITHUB_WORKSPACE}/test-infra/tools/pkg-helpers'. This composite action inherits its env from the calling workflow, so the expansion should be double-quoted: "${GITHUB_WORKSPACE}/test-infra/tools/pkg-helpers". Lower real-world risk: the runner sets GITHUB_WORKSPACE.

Locations:

- `action.yml:79`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection, script-injection

**Notes:**

Pinned actions/setup-python to a26af69be951a213d495a4c3e4e4022e16d87065 (v5) and actions/checkout to 11d5960a326750d5838078e36cf38b85af677262 (v4). ARTIFACT_NAME and BUILD_ENV_FILE now have newlines stripped with printf '%s' | tr -d '\n\r' before they are written to GITHUB_ENV. The GITHUB_WORKSPACE path given to pip install is now double-quoted. The edits are in hardened/action/action.yml. Nothing was run or tested after the changes.

