<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-upload/v20261223-191820

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-upload/v20261223-191820** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Set the artifact name' writes ARTIFACT_NAME to $GITHUB_ENV using values from inputs.repository, inputs.ref, inputs.python-version, inputs.cuda-version and inputs.arch (passed in through env vars REPOSITORY, REF, SHORT_PYTHON_VERSION, CU_VERSION and ARCH). Nothing strips newlines before the write: echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_..." >> "${GITHUB_ENV}". The '/' replacement and the sed on the Python version do not remove newlines, so an input with a newline in it can add extra environment variables. Fix: build the value first, run it through printf '%s' "$value" | tr -d '\n\r', then write it.

Locations:

- `action.yml:58`

### unpinned-uses (severity: high)

These composite steps use mutable tags instead of full 40-character commit SHAs: 'uses: actions/setup-python@v5' (line 36) and 'uses: actions/checkout@v4' (line 61).

Locations:

- `action.yml:36`
- `action.yml:61`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, unpinned-uses

**Notes:**

Both findings are fixed in action.yml.

- github-env-injection: the 'Set the artifact name' step now builds ARTIFACT_NAME into a variable first, removes newlines and carriage returns with printf '%s' | tr -d '\n\r', and only then writes it to $GITHUB_ENV. Each part of the name is built the same way as before.
- unpinned-uses: setup-python and checkout are now pinned to full commit SHAs, found with lookup_action_sha. setup-python@v5 is a26af69be951a213d495a4c3e4e4022e16d87065 and checkout@v4 is 11d5960a326750d5838078e36cf38b85af677262. The tag is kept in a trailing comment on each line.

I haven't run the action or a new analysis pass to confirm the findings are cleared.

