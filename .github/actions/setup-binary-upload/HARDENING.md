<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-upload/v20261201-180602

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-upload/v20261201-180602** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Set the artifact name' writes a value built from untrusted inputs (inputs.repository, inputs.ref, inputs.python-version, inputs.cuda-version, inputs.arch, passed in through env REPOSITORY/REF/PYTHON_VERSION/CU_VERSION/ARCH) to $GITHUB_ENV. Nothing strips newlines from the value before the write: echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}". A newline in any of these inputs would let a caller inject extra environment variables. Fix: build the value first, then run it through printf '%s' "$value" | tr -d '\n\r' before writing it.

Locations:

- `action.yml:58`

### unpinned-uses (severity: high)

The composite action references actions by mutable tag instead of a full 40-character commit SHA: 'uses: actions/setup-python@v5' and 'uses: actions/checkout@v4'.

Locations:

- `action.yml:36`
- `action.yml:61`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, unpinned-uses

**Notes:**

I fixed both findings in action.yml. I haven't run the action or a new analysis pass to confirm the fixes.

1. github-env-injection: the 'Set the artifact name' step now builds ARTIFACT_NAME in its own variable first. It removes newlines and carriage returns with printf '%s' | tr -d '\n\r' before writing to $GITHUB_ENV. Apart from those characters, the name comes out exactly as before.
2. unpinned-uses: I pinned actions/setup-python@v5 to a26af69be951a213d495a4c3e4e4022e16d87065 and actions/checkout@v4 to 11d5960a326750d5838078e36cf38b85af677262. Each keeps a '# v5' / '# v4' comment so the version stays readable. I got both commit IDs from git ls-remote.

