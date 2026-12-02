<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261109-192709

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--gather-benchmark-metadata/v20261109-192709** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

The composite step points to a branch, not a full commit SHA: `uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main`. Whoever controls that branch can change the code this action runs at any time.

Locations:

- `action.yml:38`

### script-injection (severity: high)

Rule (a): the 'Gather the metadata' step puts an expression straight into the run: script, in `if [[ -n "${{ inputs.venv }}" ]]; then` and `source "${{ inputs.venv }}"`. The input is pasted into the script text before the shell runs, so a value containing a double quote can break out of the quoting and inject commands. Fix: pass it in through env (for example `VENV: ${{ inputs.venv }}`) and use "$VENV" in the script.

Locations:

- `action.yml:57`
- `action.yml:58`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.venv }}" appears directly in run: block of step "Gather the metadata"; move to env: map

Locations:

- `action.yml:57`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.venv }}" appears directly in run: block of step "Gather the metadata"; move to env: map

Locations:

- `action.yml:58`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection, static-inline-injection

**Notes:**

I fixed all four findings in action.yml.

1. **Unpinned action:** `pytorch/test-infra/.github/actions/get-workflow-job-id` now points at commit 0569df511711f70601c984fe3a93dac324afc9ce instead of `@main`. That is the upstream commit this version was built from, so the job-id step runs the same code upstream shipped. I checked the commit with lookup_action_sha. A trailing comment notes which branch and version it came from.
2. **Script injection (same issue reported three times):** `inputs.venv` now goes into the 'Gather the metadata' step through `env:` as `VENV`. The script uses `"${VENV}"` in both the `-n` check and the `source` line. It behaves the same as before: the virtualenv is activated only when the input is set. Nothing was run to test these changes.

