<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--update-viablestrict/v20261130-201607

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--update-viablestrict/v20261130-201607** was hardened automatically. 6 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml composite steps reference actions by mutable tags rather than full 40-char commit SHAs: 'uses: actions/setup-python@v5' and 'uses: actions/checkout@v4'.

Locations:

- `action.yml:62`
- `action.yml:66`

### script-injection (severity: high)

Step 'Get latest viable commit' breaks rule (a): an expression is placed directly in the run script: '--required-checks "${{ inputs.requires }}" \'. The caller controls inputs.requires, and it is substituted into the script before bash parses it. A value containing '"' or '$(...)' can run any command it wants. It also breaks rule (b): 'echo $output' expands the script output unquoted, and that output comes from the attacker-influenced requires input.

Locations:

- `action.yml:94`
- `action.yml:98`

### script-injection (severity: high)

Step 'Push SHA to viable/strict branch' breaks rule (b): 'echo $push_result' expands push_result unquoted. push_result holds git output that includes the workflow-controlled STABLE_BRANCH and LATEST_VIABLE_SHA values.

Locations:

- `action.yml:119`

### github-env-injection (severity: high)

Step 'Get latest viable commit' writes 'echo "latest_viable_sha=$output" >> "${GITHUB_OUTPUT}"'. The value of output is derived from the untrusted inputs.requires, and it is written without first passing it through printf '%s' ... | tr -d '\n\r'. A newline in the value could inject extra outputs.

Locations:

- `action.yml:97`

### github-env-injection (severity: high)

Step 'Push SHA to viable/strict branch' writes push_result to $GITHUB_OUTPUT through a heredoc block ('echo $push_result' inside { ... } >> "${GITHUB_OUTPUT}"). push_result is git output that includes the untrusted STABLE_BRANCH input and the LATEST_VIABLE_SHA step output, and it is written without the required printf '%s' ... | tr -d '\n\r' step.

Locations:

- `action.yml:121`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.requires }}" appears directly in run: block of step "Get latest viable commit"; move to env: map

Locations:

- `action.yml:94`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection, github-env-injection, static-inline-injection

**Notes:**

Pinned actions/setup-python to a26af69be951a213d495a4c3e4e4022e16d87065 (v5) and actions/checkout to 11d5960a326750d5838078e36cf38b85af677262 (v4). Moved inputs.requires into the env var REQUIRES and passed it double-quoted. The latest_viable_sha value now has newlines stripped before it is written to GITHUB_OUTPUT, and the echo is quoted. push_result is flattened to one line, as upstream's unquoted echo did, and written in a heredoc whose delimiter is random each run. Also quoted the script path. Not tested. Unrelated to these findings: TEST_INFRA_PATH depends on GITHUB_ACTION_PATH/../../.. holding the test-infra tools/ directory. That is upstream's layout and I left it unchanged. If the mirror doesn't keep that layout, the step will fail before any of these changes matter.

