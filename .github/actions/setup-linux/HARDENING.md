<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-linux/v20261118-220128

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-linux/v20261118-220128** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml pins a composite step to a branch instead of a full 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/setup-nvidia@main`. Whoever controls the main branch can change what this step runs.

Locations:

- `action.yml:90`

### github-env-injection (severity: high)

The 'Setup useful environment variables' step builds RUNNER_ARTIFACT_DIR, RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR from the inherited process env var ${RUNNER_TEMP}. It then writes them to $GITHUB_ENV without first running `printf '%s' ... | tr -d '\n\r'` (e.g. `echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}"`). The script reads RUNNER_TEMP but does not set it, so under this check it counts as workflow-controlled. A value containing newlines could inject extra environment variables.

Locations:

- `action.yml:66`
- `action.yml:71`
- `action.yml:76`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

I pinned the setup-nvidia step, which pointed at the `main` branch, to bd1d492a2fc0fbc2310fe4ebc4c4250abdbbf25c # v20261118-220128. That is the upstream_commit in the request, so the step runs the same pytorch/test-infra snapshot this action version came from. I didn't run lookup_action_sha on `main`, because that would return whatever main is now, not this release. In the 'Setup useful environment variables' step, each value is now passed through `printf '%s' ... | tr -d '\n\r'` before it is written to $GITHUB_ENV. Each of these lines assigns from a plain variable, not a command, and the step runs as `shell: bash` with pipefail, so a failure still stops the step. Nothing was run or tested; both fixes were made by editing action.yml directly.

