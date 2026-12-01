<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261103-202628

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261103-202628** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has composite steps whose uses: refs point at a mutable branch instead of a 40-character commit SHA: 'uses: pytorch/test-infra/.github/actions/setup-uv@main' and 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main'. Whoever controls that branch controls the code these steps run.

Locations:

- `action.yml:31`
- `action.yml:115`

### github-env-injection (severity: high)

In the 'Install dependencies' step, the composite run: block writes the process env var RUNNER_TEMP to $GITHUB_ENV. This step does not set RUNNER_TEMP itself; the action inherits it from the caller. The line is 'echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV'. The value is not passed through printf '%s' ... | tr -d '\n\r' before the write, and $GITHUB_ENV is unquoted. Under rule (e), an inherited env var forwarded into a special environment file must be sanitized first.

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Both findings are fixed in action.yml. Nothing was run to test the changes.

- **unpinned-uses:** The two sub-actions, setup-uv and get-workflow-job-id, pointed at the `main` branch. Both now point at commit e9b5b0a4c36ebfde49dec880ae77705038009471, with a `# v20261103-202628` comment. I checked with lookup_action_sha that the upstream tag v20261103-202628 resolves to that commit. It's also the commit this mirror version was built from, so the sub-actions now match the rest of the action instead of following whatever `main` points to.
- **github-env-injection:** In the 'Install dependencies' step, the VIRTUAL_ENV value built from RUNNER_TEMP now has newlines removed with `printf '%s' ... | tr -d '\n\r'` before it is written. `$GITHUB_ENV` is now quoted.

