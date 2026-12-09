<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--update-viablestrict/v20261208-194157

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--update-viablestrict/v20261208-194157** was hardened automatically. 6 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has composite steps that point to version tags instead of 40-character commit SHAs: 'uses: actions/setup-python@v5' (line 62) and 'uses: actions/checkout@v4' (line 66).

Locations:

- `action.yml:62`
- `action.yml:66`

### script-injection (severity: high)

Rule (a): the 'Get latest viable commit' step puts an expression straight into the run script: '--required-checks "${{ inputs.requires }}" \'. A value containing a double quote, $(...) or backticks can break out of the quotes and run shell commands. Rule (b): the same step also expands '${TEST_INFRA_PATH}' unquoted (built from the inherited GITHUB_ACTION_PATH) and runs 'echo $output' unquoted.

Locations:

- `action.yml:94`
- `action.yml:93`
- `action.yml:98`

### script-injection (severity: high)

Rule (b): the 'Push SHA to viable/strict branch' step runs 'echo $push_result' unquoted (line 119). push_result is git output that contains the workflow-controlled STABLE_BRANCH and LATEST_VIABLE_SHA values.

Locations:

- `action.yml:119`

### github-env-injection (severity: high)

The 'Get latest viable commit' step runs 'echo "latest_viable_sha=$output" >> "${GITHUB_OUTPUT}"'. $output comes from a script that is fed inputs.requires and data from the input-supplied ClickHouse endpoint, and it is written without the printf '%s' ... | tr -d '\n\r' sanitization step, so a newline in the value can inject extra outputs.

Locations:

- `action.yml:97`

### github-env-injection (severity: high)

The 'Push SHA to viable/strict branch' step writes push_result (git push output that includes the inputs-derived STABLE_BRANCH and LATEST_VIABLE_SHA) to $GITHUB_OUTPUT through a fixed 'EOF' heredoc delimiter, with no printf '%s' ... | tr -d '\n\r' sanitization step.

Locations:

- `action.yml:116`
- `action.yml:121`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.requires }}" appears directly in run: block of step "Get latest viable commit"; move to env: map

Locations:

- `action.yml:94`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection, github-env-injection, static-inline-injection

**Notes:**

I pinned actions/setup-python to a26af69be951a213d495a4c3e4e4022e16d87065 (v5) and actions/checkout to 11d5960a326750d5838078e36cf38b85af677262 (v4). I moved inputs.requires into an env var called INPUT_REQUIRES. I quoted the script path and the echo of $output. Newlines are now stripped from latest_viable_sha before it is written to GITHUB_OUTPUT. push_result now uses a random heredoc delimiter, taken from /dev/urandom. The value is collapsed to one line, the same way upstream's unquoted echo did it, and written with quotes. Nothing has been run or tested.

