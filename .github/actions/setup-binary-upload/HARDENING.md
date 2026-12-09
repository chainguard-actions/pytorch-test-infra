<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-binary-upload/v20261208-194157

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-binary-upload/v20261208-194157** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has composite steps that reference actions by mutable tags instead of full 40-character commit SHAs: 'uses: actions/setup-python@v5' (line 36) and 'uses: actions/checkout@v4' (line 61).

Locations:

- `action.yml:36`
- `action.yml:61`

### github-env-injection (severity: high)

The step writes ARTIFACT_NAME to $GITHUB_ENV using values built from the action inputs REPOSITORY, REF, PYTHON_VERSION (through SHORT_PYTHON_VERSION), CU_VERSION and ARCH. None of them are cleaned with printf '%s' ... | tr -d '\n\r' first: echo "ARTIFACT_NAME=${REPOSITORY//\//_}_${REF//\//_}_${SHORT_PYTHON_VERSION}_${CU_VERSION}_${ARCH}" >> "${GITHUB_ENV}". A newline in any of these inputs could inject extra environment variables, for example LD_PRELOAD or PATH.

Locations:

- `action.yml:58`

### github-env-injection (severity: high)

The step writes BUILD_ENV_FILE to $GITHUB_ENV without the required printf '%s' ... | tr -d '\n\r' cleanup. The value is built from the inherited process env var RUNNER_TEMP (BUILD_ENV_FILE="${RUNNER_TEMP}/build_env_${GITHUB_RUN_ID}"), not from a literal set in the same script: echo "BUILD_ENV_FILE=${BUILD_ENV_FILE}" >> "${GITHUB_ENV}". The real risk is low because the runner sets RUNNER_TEMP, but the check's strict rule requires the cleanup step here.

Locations:

- `action.yml:85`

### script-injection (severity: high)

Rule (b): an env var is expanded without quotes in a composite run block: 'python -m pip install ${GITHUB_WORKSPACE}/test-infra/tools/pkg-helpers'. It should be quoted as "${GITHUB_WORKSPACE}/test-infra/tools/pkg-helpers" to prevent word splitting and glob expansion. The real risk is low because the runner sets GITHUB_WORKSPACE, but the check's rule treats env vars in composite actions as untrusted.

Locations:

- `action.yml:79`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection, script-injection

**Notes:**

Pinned actions/setup-python@v5 and actions/checkout@v4 to full commit SHAs, keeping the tag as a comment. Before ARTIFACT_NAME and BUILD_ENV_FILE are written to GITHUB_ENV, each value is first stored in a variable and then cleaned with printf '%s' | tr -d '\n\r'. I did not wrap a command inside another command, so a failing command still stops the step. Quoted the GITHUB_WORKSPACE path in the pip install command. The action's behaviour is otherwise the same as upstream. I edited only action.yml and did not run the action to test it.

