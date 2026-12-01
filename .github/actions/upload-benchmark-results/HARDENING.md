<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261130-201607

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261130-201607** was hardened automatically. 1 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Two composite action steps in action.yml point to a branch instead of a full 40-character commit SHA: `uses: pytorch/test-infra/.github/actions/setup-uv@main` and `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`. Because `main` can change at any time, the code these steps run can change without warning.

Locations:

- `action.yml:31`
- `action.yml:117`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses

**Notes:**

Pinned the two `uses:` references in action.yml that pointed at the `main` branch. `setup-uv` and `get-workflow-job-id` now both use pytorch/test-infra@0f3cf1accec34250b7d4c3fa899fd5353335f782 # main. I used the commit this mirror was built from, not whatever `main` points to today, so the sub-actions match the upstream release. I checked that the SHA exists with lookup_action_sha. A follow-up search of the action directory found no other `uses:` lines pointing at a branch or tag. Nothing has been run to test the change.

### Iteration 2

**Fixes applied:** github-env-injection

**Notes:**

In action.yml, the 'Install dependencies' step no longer writes the raw VIRTUAL_ENV value to $GITHUB_ENV. It now builds the path, strips newline characters with printf | tr -d '\n\r', and writes the cleaned value to "$GITHUB_ENV" (now quoted). The finding didn't list it, but I gave the DEVICE_TYPE write in the 'Get device type' step the same treatment, because that value comes from command output. Nothing else was changed, and I haven't run the action to test these edits.

