<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-upload/v20261218-182821

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-upload/v20261218-182821** was hardened automatically. 2 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

The composite action references actions by a mutable tag instead of a full 40-character commit SHA: 'uses: actions/setup-python@v5' (line 36) and 'uses: actions/checkout@v4' (line 61).

Locations:

- `action.yml:36`
- `action.yml:61`

### github-env-injection (severity: high)

Step 'Set the artifact name' writes a value built from untrusted inputs to $GITHUB_ENV without stripping newlines first. The inputs are REPOSITORY, REF, CU_VERSION and ARCH (from inputs.repository, inputs.ref, inputs.cuda-version, inputs.arch) and SHORT_PYTHON_VERSION (from inputs.python-version). The line is: echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}". A value containing a newline could add arbitrary environment variables. Fix: build the value, run it through printf '%s' "$value" | tr -d '\n\r', then write it.

Locations:

- `action.yml:58`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned actions/setup-python to a26af69be951a213d495a4c3e4e4022e16d87065 (v5) and actions/checkout to 11d5960a326750d5838078e36cf38b85af677262 (v4). The 'Set the artifact name' step now builds ARTIFACT_NAME first, strips newlines and carriage returns with printf '%s' | tr -d '\n\r', and then writes it to GITHUB_ENV. The step runs with set -e, but this change can't hide a failing command, since building the value involves no command substitution. I didn't run the action after these edits.

### Iteration 2

**Fixes applied:** script-injection

**Notes:**

In action.yml, the 'Generate env variables from pytorch_pkg_helpers' step now quotes the pip install path: "${GITHUB_WORKSPACE}/test-infra/tools/pkg-helpers". The value is a single path set by the runner, so the step behaves the same. Nothing was run to test it.

