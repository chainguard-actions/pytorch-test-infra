<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--trigger-nightly/v20261219-021841

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--trigger-nightly/v20261219-021841** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml composite step uses a mutable tag ref instead of a full 40-char commit SHA: `uses: actions/checkout@v4`.

Locations:

- `action.yml:22`

### script-injection (severity: high)

Rule (a): an expression is placed directly inside the run: script in the 'Create nightly commit' step: `pushd ${{ inputs.path }}`. Move it into an env: variable (for example CHECKOUT_PATH: ${{ inputs.path }}) and expand it with double quotes: `pushd "$CHECKOUT_PATH"`.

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

Pinned actions/checkout to 11d5960a326750d5838078e36cf38b85af677262 (v4). Moved inputs.path into env CHECKOUT_PATH and used pushd "$CHECKOUT_PATH".

