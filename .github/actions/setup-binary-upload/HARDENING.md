<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-upload/v20261210-213405

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-upload/v20261210-213405** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has composite steps that point to mutable tags instead of full commit SHAs: line 35 'uses: actions/setup-python@v5' and line 60 'uses: actions/checkout@v4'.

Locations:

- `action.yml:35`
- `action.yml:60`

### github-env-injection (severity: high)

The 'Set the artifact name' step writes caller-supplied inputs to $GITHUB_ENV without stripping newlines first: echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}". REPOSITORY, REF, CU_VERSION and ARCH come from inputs.*. A value that contains a newline can add extra environment variables. Fix: run the value through printf '%s' ... | tr -d '\n\r' before the write.

Locations:

- `action.yml:57`

### github-env-injection (severity: high)

The 'Generate env variables from pytorch_pkg_helpers' step writes BUILD_ENV_FILE to $GITHUB_ENV without stripping newlines first. BUILD_ENV_FILE is built from the inherited process variables RUNNER_TEMP and GITHUB_RUN_ID, which the script reads but does not set. This check treats any such variable as untrusted, so the write needs the printf '%s' ... | tr -d '\n\r' step: echo "BUILD_ENV_FILE=${BUILD_ENV_FILE}" >> "${GITHUB_ENV}".

Locations:

- `action.yml:84`

### script-injection (severity: high)

Rule (b): an env var expansion is not quoted. Line 78 reads 'python -m pip install ${GITHUB_WORKSPACE}/test-infra/tools/pkg-helpers'. The composite action reads GITHUB_WORKSPACE from the environment it inherits. The check says to treat such variables as untrusted when in doubt, so the expansion should be double-quoted: "${GITHUB_WORKSPACE}/test-infra/tools/pkg-helpers".

Locations:

- `action.yml:78`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection, script-injection

**Notes:**

Fixed all four findings in action.yml. Pinned actions/setup-python to a26af69be951a213d495a4c3e4e4022e16d87065 (v5) and actions/checkout to 11d5960a326750d5838078e36cf38b85af677262 (v4), with the tag kept as a comment. The ARTIFACT_NAME and BUILD_ENV_FILE values now go through printf '%s' | tr -d '\n\r' before being written to $GITHUB_ENV. The pip install path "${GITHUB_WORKSPACE}/test-infra/tools/pkg-helpers" is now double-quoted. I didn't run the action or any analysis afterwards, so these changes are untested.

