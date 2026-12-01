<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-linux/v20261112-155209

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-linux/v20261112-155209** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has a composite step that references an action by a branch name instead of a full 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/setup-nvidia@main`. Whoever controls that branch can change the code this step runs. Pin it to a commit SHA.

Locations:

- `action.yml:91`

### github-env-injection (severity: high)

The 'Setup useful environment variables' step builds values from the inherited process env var RUNNER_TEMP, which this run: script reads but does not set. It writes them to $GITHUB_ENV without sanitizing them first, e.g. `echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}"`. The same applies to RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR. A composite action inherits env from the calling workflow, so the check treats RUNNER_TEMP as untrusted. Before each write, strip newlines with `printf '%s' ... | tr -d '\n\r'`.

Locations:

- `action.yml:64`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

I fixed both findings in action.yml and haven't run the action to test the changes.

- unpinned-uses: the setup-nvidia step pointed at the `main` branch of pytorch/test-infra. It now points at commit 6f7274a0eff04dd4f8ada574e4e144610cece2c8, the upstream commit this version was built from, with a `# main` comment kept for readability. I used that commit instead of looking up where `main` points today, so setup-nvidia comes from the same upstream snapshot as this action.
- github-env-injection: RUNNER_ARTIFACT_DIR, RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR now have newlines stripped (`printf '%s' ... | tr -d '\n\r'`) before they are written to $GITHUB_ENV. The directory setup around them (rm -rf, mkdir -p) is unchanged.

