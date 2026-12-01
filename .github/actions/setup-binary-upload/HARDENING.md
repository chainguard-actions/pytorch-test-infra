<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-upload/v20261130-221525

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-upload/v20261130-221525** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Set the artifact name' writes values taken from inputs.repository, inputs.ref, inputs.python-version, inputs.cuda-version and inputs.arch (passed in through env vars REPOSITORY, REF, PYTHON_VERSION, CU_VERSION, ARCH) to $GITHUB_ENV without first removing newlines: `echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}"`. A value containing a newline can add any environment variable it likes, such as LD_PRELOAD or BASH_ENV. Fix: run the value through `printf '%s' ... | tr -d '\n\r'` before the write.

Locations:

- `action.yml:58`

### unpinned-uses (severity: high)

The composite action references actions by mutable tags instead of full commit SHAs: `uses: actions/setup-python@v5` and `uses: actions/checkout@v4`.

Locations:

- `action.yml:36`
- `action.yml:61`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, unpinned-uses

**Notes:**

Fixed both findings in action.yml.
- github-env-injection: the 'Set the artifact name' step now builds the artifact name in a variable first, removes newlines and carriage returns with printf '%s' | tr -d '\n\r', and only then writes ARTIFACT_NAME to $GITHUB_ENV. Normal names come out the same as before.
- unpinned-uses: actions/setup-python@v5 is now pinned to commit a26af69be951a213d495a4c3e4e4022e16d87065, and actions/checkout@v4 to 11d5960a326750d5838078e36cf38b85af677262. Both SHAs were looked up, not guessed, and each line keeps a trailing tag comment.
The action was not run, so the changes are untested.

