<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--trigger-nightly/v20261214-225716

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--trigger-nightly/v20261214-225716** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml composite step uses a mutable tag ref: `uses: actions/checkout@v4`. It should be pinned to a full 40-character commit SHA.

Locations:

- `action.yml:22`

### script-injection (severity: high)

Rule (a) violation: the expression ${{ inputs.path }} is placed directly in a run: script, in the line `pushd ${{ inputs.path }}`. It is also unquoted. Move it into an env: variable (for example INPUT_PATH) and write `pushd "$INPUT_PATH"`.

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

Pinned actions/checkout to commit 11d5960a326750d5838078e36cf38b85af677262, with a # v4 comment. In the 'Create nightly commit' step, inputs.path now goes through the step's env as INPUT_PATH, and the script runs pushd "$INPUT_PATH" (quoted).

