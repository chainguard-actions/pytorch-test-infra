<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--trigger-nightly/v20261130-221525

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--trigger-nightly/v20261130-221525** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

The composite step uses a version tag instead of a full 40-character commit SHA: `uses: actions/checkout@v4`.

Locations:

- `action.yml:22`

### script-injection (severity: high)

Rule (a): an expression is placed straight into the run: script with `pushd ${{ inputs.path }}`. Whoever controls the input can inject shell commands. Fix: pass the value through an env: variable (for example INPUT_PATH: ${{ inputs.path }}) and quote it, as in `pushd "$INPUT_PATH"`.

Locations:

- `action.yml:31`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.path }}" appears directly in run: block of step "Create nightly commit"; move to env: map

Locations:

- `action.yml:31`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection, static-inline-injection

**Notes:**

Pinned actions/checkout to commit 11d5960a326750d5838078e36cf38b85af677262 (v4) and added a # v4 comment. Moved inputs.path into the step's env: block as INPUT_PATH and changed the line to pushd "$INPUT_PATH" (double-quoted). Nothing was run or tested after the edits.

