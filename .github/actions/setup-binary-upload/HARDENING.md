<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-upload/v20261218-031306

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-upload/v20261218-031306** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has composite steps whose uses: refs point to mutable tags instead of full 40-character commit SHAs: 'uses: actions/setup-python@v5' (line 36) and 'uses: actions/checkout@v4' (line 61).

Locations:

- `action.yml:36`
- `action.yml:61`

### github-env-injection (severity: high)

The 'Set the artifact name' step writes values taken from inputs (REPOSITORY, REF, CU_VERSION, ARCH, and SHORT_PYTHON_VERSION, which is built from PYTHON_VERSION) to $GITHUB_ENV. The line is: echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}". Nothing strips newlines first (no printf '%s' ... | tr -d '\n\r'). An input containing a newline could therefore add any environment variable it likes, such as LD_PRELOAD or BASH_ENV, for later steps. Fix: build the value, pass it through printf '%s' "$value" | tr -d '\n\r', and only then write it.

Locations:

- `action.yml:58`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Both findings are fixed in action.yml. Nothing was run or tested.

- **unpinned-uses:** actions/setup-python is now pinned to commit a26af69be951a213d495a4c3e4e4022e16d87065 (v5) and actions/checkout to commit 11d5960a326750d5838078e36cf38b85af677262 (v4). Both SHAs came from a lookup, and the tag name is kept as a trailing comment.
- **github-env-injection:** The 'Set the artifact name' step now builds the artifact name first and strips newlines and carriage returns from it with printf '%s' | tr -d '\n\r' before writing it to $GITHUB_ENV. The name itself is built exactly as before.

