<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261125-223308

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261125-223308** was hardened automatically. 1 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has composite steps that point at a mutable branch instead of a full 40-character commit SHA: 'uses: pytorch/test-infra/.github/actions/setup-uv@main' and 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main'. Pin both to a commit SHA.

Locations:

- `action.yml:31`
- `action.yml:118`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses

**Notes:**

In action.yml, I pinned the two composite steps that used @main (pytorch/test-infra/.github/actions/setup-uv and pytorch/test-infra/.github/actions/get-workflow-job-id) to d50cbade0e174f113111122f50b7a814b9b4c61d, with a '# main' comment after each. That is the upstream_commit this version (v20261125-223308) was built from, so both sub-actions match the code they shipped with. The current tip of main resolves to 4fb10c14e852de185afae6dc3584bb720ab1a074; I didn't use it because main has moved on since this release. I did not look up d50cbade separately; it is the commit given in the request. Nothing was run or tested.

### Iteration 2

**Fixes applied:** github-env-injection

**Notes:**

I fixed the finding in action.yml's 'Install dependencies' step. The VIRTUAL_ENV path built from RUNNER_TEMP now goes through printf | tr -d '\n\r' before it is written to "$GITHUB_ENV" (now quoted). The `export VIRTUAL_ENV` line is unchanged.

I also made one change the finding didn't ask for. In the 'Get device type' step, DEVICE_TYPE comes from command output (nvidia-smi, rocminfo and similar), and it now has newlines removed with bash parameter expansion before it is written to GITHUB_ENV. Parameter expansion leaves those commands' exit status alone, so the step still fails when they fail. Neither change has been run or tested.

