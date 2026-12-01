<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--trigger-nightly/v20261130-212134

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--trigger-nightly/v20261130-212134** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Composite step uses a mutable tag instead of a full commit SHA: 'uses: actions/checkout@v4'.

Locations:

- `action.yml:22`

### script-injection (severity: high)

Rule (a): an expression is placed directly in the run: script, unquoted: 'pushd ${{ inputs.path }}'. A crafted path input can inject shell commands. Fix: pass the input through an env variable (e.g. INPUT_PATH: ${{ inputs.path }}) and use pushd "$INPUT_PATH".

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

Pinned actions/checkout to commit 11d5960a326750d5838078e36cf38b85af677262 and kept '# v4' as a comment. In the 'Create nightly commit' step, inputs.path now goes in through an env variable (INPUT_PATH), and the script runs pushd "$INPUT_PATH" (quoted) instead of putting the expression directly in the script. Nothing was run to test these changes.

