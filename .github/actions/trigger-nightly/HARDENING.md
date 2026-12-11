<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--trigger-nightly/v20261211-003156

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--trigger-nightly/v20261211-003156** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the GitHub Actions expression `${{ inputs.path }}` is placed directly inside the run: script in the line `pushd ${{ inputs.path }}`. The value is substituted into the script before the shell runs it, so shell metacharacters in the input are executed as commands. Fix: pass it through env (e.g. INPUT_PATH: ${{ inputs.path }}) and use `pushd "$INPUT_PATH"`.

Locations:

- `action.yml:31`

### unpinned-uses (severity: high)

The composite step uses a mutable tag instead of a full 40-character commit SHA: `uses: actions/checkout@v4`.

Locations:

- `action.yml:22`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.path }}" appears directly in run: block of step "Create nightly commit"; move to env: map

Locations:

- `action.yml:31`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection, static-inline-injection, unpinned-uses

**Notes:**

Moved inputs.path into env as INPUT_PATH and changed the line to pushd "$INPUT_PATH". Pinned actions/checkout@v4 to commit 11d5960a326750d5838078e36cf38b85af677262, with '# v4' kept as a comment. Not tested by running the action.

