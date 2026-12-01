<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261118-220128

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261118-220128** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has composite steps that point to a branch instead of a full 40-character commit SHA: 'uses: pytorch/test-infra/.github/actions/setup-uv@main' and 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main'. Anyone who can push to that branch can change the code these steps run. Pin both to a commit SHA.

Locations:

- `action.yml:31`
- `action.yml:116`

### github-env-injection (severity: high)

The 'Install dependencies' step runs 'echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV'. RUNNER_TEMP is an inherited process env var, not a value set inside this run: block, and it is written to $GITHUB_ENV without the printf '%s' ... | tr -d '\n\r' sanitization step. The $GITHUB_ENV path is also unquoted. Strip newlines from the value first, then write it to "$GITHUB_ENV" (quoted).

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

I fixed both findings in hardened/action/action.yml.

- unpinned-uses: the two sub-actions (setup-uv and get-workflow-job-id) now point at the full commit bd1d492a2fc0fbc2310fe4ebc4c4250abdbbf25c instead of @main, with a '# main @ v20261118-220128' comment. That commit comes from the request's upstream_commit, which is the commit this release was built from. I did not resolve it with lookup_action_sha. Both sub-actions are in the same pytorch/test-infra repo, so they now run the code from this release instead of whatever main holds.

- github-env-injection: the 'Install dependencies' step now removes newlines from the VIRTUAL_ENV value with printf '%s' ... | tr -d '\n\r' and writes it to "$GITHUB_ENV" with the path quoted.

- Beyond the findings: I also quoted $GITHUB_ENV in the DEVICE_NAME and DEVICE_TYPE writes. DEVICE_TYPE comes from the output of device tools, so I strip its newlines before writing it.

Nothing was run to test these changes.

