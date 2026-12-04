<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-upload/v20261203-165915

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-upload/v20261203-165915** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Set the artifact name' writes values taken from workflow inputs (REPOSITORY, REF, CU_VERSION, ARCH, and SHORT_PYTHON_VERSION, which comes from PYTHON_VERSION) to $GITHUB_ENV without stripping newlines first: echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}". The only change made is replacing '/' with '_'. A value containing a newline could add any extra environment variable for later steps. Fix: build the value, then run it through printf '%s' "$value" | tr -d '\n\r' before writing.

Locations:

- `action.yml:58`

### unpinned-uses (severity: high)

Two composite steps use version tags instead of full commit SHAs: 'uses: actions/setup-python@v5' (line 36) and 'uses: actions/checkout@v4' (line 61).

Locations:

- `action.yml:36`
- `action.yml:61`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, unpinned-uses

**Notes:**

I fixed both findings in action.yml.

- github-env-injection: the 'Set the artifact name' step now builds the artifact name in a variable first and removes newlines and carriage returns with printf '%s' | tr -d '\n\r' before writing it to $GITHUB_ENV. The capture runs tr as a single command, not wrapped around another command substitution, so the step still stops on an error the way it did before.
- unpinned-uses: actions/setup-python is now pinned to a26af69be951a213d495a4c3e4e4022e16d87065 (# v5) and actions/checkout to 11d5960a326750d5838078e36cf38b85af677262 (# v4). I got both SHAs from lookup_action_sha.

I haven't run the action or a new analysis pass. The 'Generate env variables' step also writes to $GITHUB_ENV, but I left it alone: the value it writes is built only from RUNNER_TEMP and GITHUB_RUN_ID, which the runner sets, not from any input.

