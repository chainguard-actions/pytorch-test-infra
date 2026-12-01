<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261112-155209

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261112-155209** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Composite action steps use mutable branch refs instead of full 40-char commit SHAs: 'uses: pytorch/test-infra/.github/actions/setup-uv@main' (line 31) and 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main' (line 115).

Locations:

- `action.yml:31`
- `action.yml:115`

### github-env-injection (severity: high)

Step 'Install dependencies' writes the inherited process env var RUNNER_TEMP to $GITHUB_ENV with no sanitization: 'echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV'. The script reads RUNNER_TEMP but does not compute it. A composite action inherits its env from the calling workflow, so this value counts as workflow-controlled. Strip newlines first, e.g. safe=$(printf '%s' "$RUNNER_TEMP/benchmark-upload-venv" | tr -d '\n\r'), then write VIRTUAL_ENV=$safe to "$GITHUB_ENV".

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

I fixed both findings in action.yml.

1. Unpinned `uses:` references: the two sub-actions (setup-uv and get-workflow-job-id) used to point at `@main`. Both now point at commit 6f7274a0eff04dd4f8ada574e4e144610cece2c8 with a `# v20261112-155209` comment. That is the upstream commit this version was built from, and I confirmed it exists with lookup_action_sha, so the sub-actions match the action's own version instead of following main.

2. Unsanitized write to `$GITHUB_ENV`: the 'Install dependencies' step now strips newlines and carriage returns from the venv path before writing it (`tr -d '\n\r'`), and it writes `VIRTUAL_ENV=$safe_venv` to a quoted `"$GITHUB_ENV"`. The pipe-to-`tr` can't hide an error here because the command before it is the built-in printf, not a command that might fail.

I haven't run the action or the analysis again to check the result.

