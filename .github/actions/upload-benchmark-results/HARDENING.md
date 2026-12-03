<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261112-155209

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261112-155209** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Two composite steps in action.yml point at a mutable branch instead of a full 40-character commit SHA: line 31 `uses: pytorch/test-infra/.github/actions/setup-uv@main` and line 115 `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`. Whatever is pushed to that branch runs in every caller. Pin both to a commit SHA.

Locations:

- `action.yml:31`
- `action.yml:115`

### github-env-injection (severity: high)

The 'Install dependencies' step writes `echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV`. This script does not set RUNNER_TEMP; it reads it from the environment it inherits. In a composite action that environment comes from the calling workflow, so the check treats it as workflow-controlled. The value is not sanitized with `printf '%s' ... | tr -d '\n\r'` before the write.

Locations:

- `action.yml:41`

### github-env-injection (severity: high)

The 'Get device type' step writes `echo "DEVICE_TYPE=$DEVICE_TYPE" >> $GITHUB_ENV` without sanitizing it (`printf '%s' ... | tr -d '\n\r'`). Which branch sets DEVICE_TYPE depends on DEVICE_NAME, an inherited env var. If DEVICE_NAME matches none of the branches, the script never sets DEVICE_TYPE, so it writes whatever DEVICE_TYPE the calling workflow passed in. Even when it is set, the value is command output (nvidia-smi, rocminfo, lscpu, etc.) that goes into GITHUB_ENV without newlines being stripped.

Locations:

- `action.yml:98`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

I fixed all three findings in action.yml. I haven't run the action, so none of this is tested yet.

- **Unpinned actions:** the setup-uv and get-workflow-job-id steps now point at pytorch/test-infra commit 6f7274a0eff04dd4f8ada574e4e144610cece2c8 (labelled # v20261112-155209). That's the upstream commit this version was built from, and I confirmed the SHA exists in pytorch/test-infra. Both used `@main` before.
- **VIRTUAL_ENV write:** the value is now passed through `printf '%s' | tr -d '\n\r'` before it goes into $GITHUB_ENV, and $GITHUB_ENV is now quoted.
- **DEVICE_TYPE write:** same newline stripping and quoting. If DEVICE_TYPE is never set, the step still fails under `set -u`, as it did upstream.

I left the DEVICE_NAME write alone because it only ever writes fixed values chosen inside the script.

