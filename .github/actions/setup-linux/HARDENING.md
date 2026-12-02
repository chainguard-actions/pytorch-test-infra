<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-linux/v20261103-202628

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-linux/v20261103-202628** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Composite step references an action by mutable branch ref instead of a 40-char commit SHA: `uses: pytorch/test-infra/.github/actions/setup-nvidia@main`.

Locations:

- `action.yml:90`

### github-env-injection (severity: high)

Step 'Setup useful environment variables' writes values derived from the inherited process env var RUNNER_TEMP (not computed within the run block) to $GITHUB_ENV without the `printf '%s' ... | tr -d '\n\r'` sanitization step: e.g. `echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}"` (also RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR on lines 71 and 76).

Locations:

- `action.yml:66`
- `action.yml:71`
- `action.yml:76`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned pytorch/test-infra/.github/actions/setup-nvidia to e9b5b0a4c36ebfde49dec880ae77705038009471, the upstream commit this version was built from, so the sub-action matches this release. Sanitized RUNNER_ARTIFACT_DIR, RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR with printf '%s' | tr -d '\n\r' before writing them to $GITHUB_ENV.

