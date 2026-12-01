<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-upload/v20261130-212134

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-upload/v20261130-212134** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml refers to actions by mutable tag instead of a full 40-character commit SHA: `uses: actions/setup-python@v5` (line 36) and `uses: actions/checkout@v4` (line 61).

Locations:

- `action.yml:36`
- `action.yml:61`

### github-env-injection (severity: high)

The 'Set the artifact name' step writes values built from untrusted inputs (inputs.repository, inputs.ref, inputs.python-version, inputs.cuda-version, inputs.arch, passed in through env vars REPOSITORY, REF, PYTHON_VERSION, CU_VERSION, ARCH) to $GITHUB_ENV. Newlines are never stripped before the write: `echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}"`. A value containing a newline can inject extra environment variables. Strip CR/LF with `printf '%s' ... | tr -d '\n\r'` before writing.

Locations:

- `action.yml:58`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned actions/setup-python to a26af69be951a213d495a4c3e4e4022e16d87065 (v5) and actions/checkout to 11d5960a326750d5838078e36cf38b85af677262 (v4). The 'Set the artifact name' step now builds ARTIFACT_NAME in a variable first, then removes CR/LF with printf '%s' | tr -d '\n\r' before writing it to $GITHUB_ENV. The name format is the same as before. Nothing was run to test these changes.

