<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-upload/v20261203-172100

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-upload/v20261203-172100** was hardened automatically. 2 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

The 'Set the artifact name' step writes values taken straight from inputs (REPOSITORY, REF, PYTHON_VERSION via SHORT_PYTHON_VERSION, CU_VERSION, ARCH) into $GITHUB_ENV without stripping newlines first: echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}". An input that contains a newline can add arbitrary environment variables. Pass each value (or the whole name) through printf '%s' ... | tr -d '\n\r' before writing.

Locations:

- `action.yml:58`

### unpinned-uses (severity: high)

Composite action steps reference actions by mutable tags instead of full commit SHAs: 'uses: actions/setup-python@v5' (line 36) and 'uses: actions/checkout@v4' (line 61).

Locations:

- `action.yml:36`
- `action.yml:61`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, unpinned-uses

**Notes:**

I changed the 'Set the artifact name' step in action.yml. It now builds the full artifact name in a variable first, removes any newline or carriage-return characters with printf '%s' | tr -d '\n\r', and only then writes it to $GITHUB_ENV. I also pinned actions/setup-python@v5 to a26af69be951a213d495a4c3e4e4022e16d87065 and actions/checkout@v4 to 11d5960a326750d5838078e36cf38b85af677262. Both SHAs came from looking up the tags, and the tag names are kept as trailing comments. I haven't run the action or any tests after these edits.

### Iteration 2

**Fixes applied:** script-injection

**Notes:**

Put double quotes around ${GITHUB_WORKSPACE}/test-infra/tools/pkg-helpers in the pip install line (action.yml line 85), so the shell no longer splits the path on whitespace or expands globs in it. Nothing else changed.

