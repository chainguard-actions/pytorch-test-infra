<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-upload/v20261215-213929

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-upload/v20261215-213929** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has composite steps whose `uses:` refs are version tags, not full commit SHAs: `uses: actions/setup-python@v5` (line 36) and `uses: actions/checkout@v4` (line 65).

Locations:

- `action.yml:36`
- `action.yml:65`

### github-env-injection (severity: high)

The 'Set the artifact name' step writes `ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}` to $GITHUB_ENV. These values come from inputs.repository, inputs.ref, inputs.python-version, inputs.cuda-version and inputs.arch, and nothing runs `printf '%s' ... | tr -d '\n\r'` on them first. The sed call only changes the first line of PYTHON_VERSION, so its other lines pass through, and the other inputs are not cleaned at all. A value with a newline in it can add extra variables to GITHUB_ENV, such as LD_PRELOAD or BASH_ENV.

Locations:

- `action.yml:62`

### github-env-injection (severity: high)

The 'Generate env variables from pytorch_pkg_helpers' step writes `echo "BUILD_ENV_FILE=${BUILD_ENV_FILE}" >> "${GITHUB_ENV}"`. BUILD_ENV_FILE is built from the inherited process env vars RUNNER_TEMP and GITHUB_RUN_ID, and it is not passed through the `printf '%s' ... | tr -d '\n\r'` step before the write. The risk is low because the runner normally sets these variables. Still, the check requires the newline strip for any value that was not computed as a literal inside the script.

Locations:

- `action.yml:83`

### script-injection (severity: high)

Rule (b): an env var is expanded without quotes in a composite run block: `python -m pip install ${GITHUB_WORKSPACE}/test-infra/tools/pkg-helpers`. The workspace path is not quoted, so the shell splits it on whitespace and expands glob characters. Quote it: `"${GITHUB_WORKSPACE}/test-infra/tools/pkg-helpers"`.

Locations:

- `action.yml:77`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection, script-injection

**Notes:**

Pinned actions/setup-python@v5 to a26af69be951a213d495a4c3e4e4022e16d87065 and actions/checkout@v4 to 11d5960a326750d5838078e36cf38b85af677262, each with a comment naming its tag. Both values written to GITHUB_ENV (ARTIFACT_NAME and BUILD_ENV_FILE) now go through printf '%s' | tr -d '\n\r' first. Each value is put in its own variable before the strip, so a failing command still stops the step under set -e. Put double quotes around the GITHUB_WORKSPACE path in the pip install command. Nothing was run or tested after these edits.

