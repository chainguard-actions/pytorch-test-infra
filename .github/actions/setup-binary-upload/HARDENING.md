<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-upload/v20261203-022143

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-upload/v20261203-022143** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml references actions by mutable tags instead of 40-char commit SHAs: 'uses: actions/setup-python@v5' and 'uses: actions/checkout@v4'.

Locations:

- `action.yml:36`
- `action.yml:61`

### github-env-injection (severity: high)

Step 'Set the artifact name' writes values derived from untrusted inputs (inputs.repository, inputs.ref, inputs.python-version, inputs.cuda-version, inputs.arch via env REPOSITORY/REF/PYTHON_VERSION/CU_VERSION/ARCH) to $GITHUB_ENV without the printf '%s' ... | tr -d '\n\r' sanitization: echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}". A newline in any input lets an attacker inject arbitrary environment variables.

Locations:

- `action.yml:58`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

I pinned both actions in action.yml to full commit SHAs found with lookup_action_sha, keeping the tag as a comment: actions/setup-python@a26af69be951a213d495a4c3e4e4022e16d87065 # v5 and actions/checkout@11d5960a326750d5838078e36cf38b85af677262 # v4. In the 'Set the artifact name' step, the ARTIFACT_NAME value is now passed through printf '%s' | tr -d '\n\r' before it is written to $GITHUB_ENV, so a newline in any input can no longer add extra environment variables. The step builds the name exactly as before. Nothing was run to test these changes.

