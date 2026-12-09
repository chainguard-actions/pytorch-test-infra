<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-upload/v20261208-223425

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-upload/v20261208-223425** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Set the artifact name' writes ARTIFACT_NAME to $GITHUB_ENV using values taken from inputs (REPOSITORY, REF, CU_VERSION, ARCH, PYTHON_VERSION) through env vars, and never strips newlines with printf '%s' ... | tr -d '\n\r' first. A value containing a newline could add arbitrary environment variables. Offending line: echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}"

Locations:

- `action.yml:58`

### unpinned-uses (severity: high)

These composite steps reference actions by mutable tag instead of a full 40-character commit SHA: 'uses: actions/setup-python@v5' and 'uses: actions/checkout@v4'.

Locations:

- `action.yml:36`
- `action.yml:61`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, unpinned-uses

**Notes:**

In action.yml, the 'Set the artifact name' step now builds the artifact name first, strips newline and carriage-return characters with printf '%s' | tr -d '\n\r', and only then writes ARTIFACT_NAME to $GITHUB_ENV. Pinned actions/setup-python@v5 to a26af69be951a213d495a4c3e4e4022e16d87065 and actions/checkout@v4 to 11d5960a326750d5838078e36cf38b85af677262, both looked up with lookup_action_sha and keeping the tag as a trailing comment. Nothing was run to test these changes.

