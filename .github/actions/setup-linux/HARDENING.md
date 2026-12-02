<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-linux/v20261201-180602

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-linux/v20261201-180602** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml refers to another action by a branch name instead of a full commit SHA: `uses: pytorch/test-infra/.github/actions/setup-nvidia@main`. Whoever controls the main branch of pytorch/test-infra decides what code this step runs. Pin it to a 40-character commit SHA.

Locations:

- `action.yml:88`

### github-env-injection (severity: high)

The 'Setup useful environment variables' step builds RUNNER_ARTIFACT_DIR, RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR from the inherited process env var RUNNER_TEMP. It then writes them to $GITHUB_ENV without the `printf '%s' ... | tr -d '\n\r'` sanitization step, e.g. `echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}"`. In a composite action, inherited env is controlled by the calling workflow. A value containing a newline could inject extra variables into later steps.

Locations:

- `action.yml:66`
- `action.yml:70`
- `action.yml:75`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

I fixed both findings in hardened/action/action.yml.

- **unpinned-uses:** the nested action `pytorch/test-infra/.github/actions/setup-nvidia@main` now points at commit 84353f0b40fa26bb5870b9c93a2f1d1939d432d3, with a `# main` comment. This is the same upstream commit this mirror version was built from, and I confirmed it exists with lookup_action_sha. It runs whatever setup-nvidia was at that commit, not today's main.
- **github-env-injection:** RUNNER_ARTIFACT_DIR, RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR now have newlines stripped with `printf '%s' ... | tr -d '\n\r'` before they are written to $GITHUB_ENV. The directories are still created and cleaned exactly as upstream does it.

