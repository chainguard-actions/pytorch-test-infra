<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-upload/v20261130-235633

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-upload/v20261130-235633** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Composite action steps reference actions by mutable tag instead of a full 40-char commit SHA: 'uses: actions/setup-python@v5' (line 36) and 'uses: actions/checkout@v4' (line 61).

Locations:

- `action.yml:36`
- `action.yml:61`

### github-env-injection (severity: high)

Step 'Set the artifact name' writes values derived from untrusted inputs (inputs.repository, inputs.ref, inputs.cuda-version, inputs.arch, inputs.python-version via env vars REPOSITORY, REF, CU_VERSION, ARCH, PYTHON_VERSION) to $GITHUB_ENV without the sanitization step printf '%s' ... | tr -d '\n\r': echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}". A value with a newline in it could inject extra environment variables, such as LD_PRELOAD or BASH_ENV.

Locations:

- `action.yml:58`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

I pinned actions/setup-python to a26af69be951a213d495a4c3e4e4022e16d87065 (v5) and actions/checkout to 11d5960a326750d5838078e36cf38b85af677262 (v4). Both SHAs came from lookup_action_sha. In the 'Set the artifact name' step, the artifact name is now built into a variable first, then CR/LF are removed with printf '%s' | tr -d '\n\r' before it is written to $GITHUB_ENV. I haven't run the action, and no new analysis pass has been done to confirm the findings are cleared.

