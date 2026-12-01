<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-linux/v20261103-202628

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-linux/v20261103-202628** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

A composite action step references a mutable branch instead of a full 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/setup-nvidia@main`. Anyone who can push to the main branch of pytorch/test-infra controls the code this step runs. Pin it to a commit SHA.

Locations:

- `action.yml:90`

### github-env-injection (severity: high)

Step 'Setup useful environment variables' writes values built from the inherited process env var RUNNER_TEMP to $GITHUB_ENV without first stripping newlines. The script does not set RUNNER_TEMP itself, so under this check it counts as workflow-controlled. The affected lines are RUNNER_ARTIFACT_DIR="${RUNNER_TEMP}/artifacts"; echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}", and the same pattern for RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR. Before each write, clean the value with printf '%s' ... | tr -d '\n\r'.

Locations:

- `action.yml:66`
- `action.yml:71`
- `action.yml:76`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Both findings are fixed in action.yml. I haven't run the action to test the changes.

1. Unpinned action: the step that installs the NVIDIA driver used pytorch/test-infra/.github/actions/setup-nvidia@main. It is now pinned to e9b5b0a4c36ebfde49dec880ae77705038009471, the upstream commit this version was built from. I took that SHA from the request rather than looking up where main points today, because it is the snapshot that matches this release. I left a comment noting it was main at v20261103-202628.

2. Newlines in $GITHUB_ENV: in the 'Setup useful environment variables' step, the artifacts, test-results and docs directory paths now have newline and carriage-return characters removed (printf '%s' ... | tr -d '\n\r') before they are written. The directories themselves are still removed and recreated exactly as upstream did. The step runs under bash's pipefail setting, so wrapping the pipeline this way doesn't hide a failed command.

