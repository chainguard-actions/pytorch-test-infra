<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--setup-linux/v20261109-192709

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--setup-linux/v20261109-192709** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has a composite step that points to a branch instead of a full 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/setup-nvidia@main`. Whoever controls that branch controls the code this step runs.

Locations:

- `action.yml:90`

### github-env-injection (severity: high)

The 'Setup useful environment variables' step builds RUNNER_ARTIFACT_DIR, RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR from the inherited process env var ${RUNNER_TEMP}. The script reads RUNNER_TEMP but does not set it. Each value is written to $GITHUB_ENV (e.g. `echo "RUNNER_ARTIFACT_DIR=${RUNNER_ARTIFACT_DIR}" >> "${GITHUB_ENV}"`) without first running `printf '%s' ... | tr -d '\n\r'` on it. Under the check's rule (e), an env var inherited by a composite action counts as controlled by the calling workflow.

Locations:

- `action.yml:66`
- `action.yml:71`
- `action.yml:76`

### script-injection (severity: high)

Rule (b): the 'Needs nvidia driver?' step expands an inherited env var without quotes: `echo "does=${needs}" >> $GITHUB_OUTPUT`. The rule says to treat env vars in composite-action run: blocks as untrusted, so the expansion should be double-quoted ("$GITHUB_OUTPUT").

Locations:

- `action.yml:87`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection, script-injection

**Notes:**

I fixed all three findings in hardened/action/action.yml. (1) The setup-nvidia step used the main branch. It is now pinned to 0569df511711f70601c984fe3a93dac324afc9ce, the commit this action version was built from. I confirmed with lookup_action_sha that this commit exists in pytorch/test-infra, and kept 'main' in a trailing comment. (2) RUNNER_ARTIFACT_DIR, RUNNER_TEST_RESULTS_DIR and RUNNER_DOCS_DIR now go through printf '%s' | tr -d '\n\r' before they are written to $GITHUB_ENV. The directories are still created from the original paths. (3) $GITHUB_OUTPUT is now double-quoted in the 'Needs nvidia driver?' step. Nothing was run or tested after the edits.

