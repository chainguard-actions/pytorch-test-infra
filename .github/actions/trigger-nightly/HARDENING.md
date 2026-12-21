<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--trigger-nightly/v20261218-182821

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--trigger-nightly/v20261218-182821** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the 'Create nightly commit' step puts a GitHub Actions expression straight into its run: script with `pushd ${{ inputs.path }}`. The input is pasted into the script text and unquoted, so shell metacharacters in it would run as commands. Pass it through env (e.g. INPUT_PATH: ${{ inputs.path }}) and use `pushd "$INPUT_PATH"`.

Locations:

- `action.yml:31`

### unpinned-uses (severity: high)

The composite step references `uses: actions/checkout@v4`. That is a mutable tag, not a full 40-character commit SHA.

Locations:

- `action.yml:22`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.path }}" appears directly in run: block of step "Create nightly commit"; move to env: map

Locations:

- `action.yml:31`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection, unpinned-uses, static-inline-injection

**Notes:**

Pinned actions/checkout to 11d5960a326750d5838078e36cf38b85af677262 (v4). Moved inputs.path into the step's env as INPUT_PATH and used pushd "$INPUT_PATH".

