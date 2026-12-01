<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-upload/v20261130-201607

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-upload/v20261130-201607** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has composite steps that point to version tags instead of full 40-character commit SHAs: 'uses: actions/setup-python@v5' (line 35) and 'uses: actions/checkout@v4' (line 60). Tags can be moved, so a changed tag would change the code this action runs.

Locations:

- `action.yml:35`
- `action.yml:60`

### github-env-injection (severity: high)

The 'Set the artifact name' step writes values built from inputs (REPOSITORY, REF, CU_VERSION and ARCH, passed in through env from inputs.*) to $GITHUB_ENV without cleaning them first: echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}". There is no printf '%s' ... | tr -d '\n\r' step before the write, so a newline in an input could add extra environment variables.

Locations:

- `action.yml:57`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned actions/setup-python to a26af69be951a213d495a4c3e4e4022e16d87065 (# v5) and actions/checkout to 11d5960a326750d5838078e36cf38b85af677262 (# v4). The 'Set the artifact name' step now builds ARTIFACT_NAME into a variable first, removes newline and carriage-return characters with printf '%s' | tr -d '\n\r', and only then writes it to $GITHUB_ENV. The name it produces is otherwise unchanged. Nothing was run or tested.

