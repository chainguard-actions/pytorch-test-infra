<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--trigger-nightly/v20261218-031306

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--trigger-nightly/v20261218-031306** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml composite step references a tag, not a full commit SHA: `uses: actions/checkout@v4`.

Locations:

- `action.yml:21`

### script-injection (severity: high)

Sub-rule (a): an expression is placed straight into the run: script of the 'Create nightly commit' step: `pushd ${{ inputs.path }}`. The value of inputs.path is pasted into the bash script before it runs, so it can inject shell commands. Fix: set it through env (e.g. INPUT_PATH: ${{ inputs.path }}) and use `pushd "$INPUT_PATH"`.

Locations:

- `action.yml:30`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.path }}" appears directly in run: block of step "Create nightly commit"; move to env: map

Locations:

- `action.yml:31`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection, static-inline-injection

**Notes:**

Pinned actions/checkout to 11d5960a326750d5838078e36cf38b85af677262 (v4). Moved inputs.path into the step env as INPUT_PATH and changed the line to pushd "$INPUT_PATH" in the 'Create nightly commit' step.

