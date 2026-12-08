<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-upload/v20261208-132919

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-upload/v20261208-132919** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Set the artifact name' writes a value built from untrusted inputs (inputs.repository, inputs.ref, inputs.python-version, inputs.cuda-version, inputs.arch, passed in through env vars REPOSITORY/REF/PYTHON_VERSION/CU_VERSION/ARCH) to $GITHUB_ENV. The value is not sanitized with printf '%s' ... | tr -d '\n\r' first: `echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}"`. If a value contains a newline, it can add extra environment variables, such as LD_PRELOAD or BASH_ENV, for later steps.

Locations:

- `action.yml:58`

### unpinned-uses (severity: high)

Composite action steps reference actions by a mutable tag instead of a full 40-character commit SHA: `uses: actions/setup-python@v5` (line 36) and `uses: actions/checkout@v4` (line 61).

Locations:

- `action.yml:36`
- `action.yml:61`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, unpinned-uses

**Notes:**

Both findings are fixed in action.yml. I haven't run the action to test the changes.

- **github-env-injection:** the 'Set the artifact name' step now builds the artifact name in a variable first, removes any newline or carriage-return characters with printf '%s' ... | tr -d '\n\r', and only then writes ARTIFACT_NAME to $GITHUB_ENV. A newline in an input can no longer add extra environment variables for later steps.
- **unpinned-uses:** actions/setup-python is now pinned to commit a26af69be951a213d495a4c3e4e4022e16d87065 (# v5) and actions/checkout to 11d5960a326750d5838078e36cf38b85af677262 (# v4). I looked both up from the tags rather than guessing them.

