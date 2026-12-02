<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--update-viablestrict/v20261201-180602

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--update-viablestrict/v20261201-180602** was hardened automatically. 6 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

These composite steps in action.yml point to version tags, not full commit SHAs: 'uses: actions/setup-python@v5' (line 62) and 'uses: actions/checkout@v4' (line 66). Pin each one to a 40-character commit SHA.

Locations:

- `action.yml:62`
- `action.yml:66`

### script-injection (severity: high)

Rule (a): in the 'Get latest viable commit' step, the run script inserts an expression straight into the shell command: '--required-checks "${{ inputs.requires }}" \'. Anyone who controls the input can inject shell commands. Move the value into an env: variable and expand it with double quotes. Rule (b): the same step also expands variables without quotes in 'python ${TEST_INFRA_PATH}/tools/scripts/...' and 'echo $output'.

Locations:

- `action.yml:94`
- `action.yml:98`

### script-injection (severity: high)

Rule (b): in the 'Push SHA to viable/strict branch' step, 'echo $push_result' is unquoted. push_result holds git output that includes the workflow-controlled STABLE_BRANCH and LATEST_VIABLE_SHA values. Wrap it in double quotes.

Locations:

- `action.yml:119`

### github-env-injection (severity: high)

In the 'Get latest viable commit' step, 'echo "latest_viable_sha=$output" >> "${GITHUB_OUTPUT}"' writes the script's output to GITHUB_OUTPUT. That output comes from untrusted inputs (inputs.requires, the ClickHouse settings), and nothing removes newlines first (printf '%s' ... | tr -d '\n\r'). An embedded newline could add extra outputs.

Locations:

- `action.yml:97`

### github-env-injection (severity: high)

In the 'Push SHA to viable/strict branch' step, push_result is written to GITHUB_OUTPUT through a fixed 'EOF' heredoc delimiter with no sanitizing. push_result is git output that includes the workflow-controlled STABLE_BRANCH and LATEST_VIABLE_SHA values, so a value containing a line that reads 'EOF' could end the block early and add extra outputs. Remove newlines from the value with printf '%s' ... | tr -d '\n\r' before writing it.

Locations:

- `action.yml:118`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.requires }}" appears directly in run: block of step "Get latest viable commit"; move to env: map

Locations:

- `action.yml:94`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection, github-env-injection, static-inline-injection

**Notes:**

I made all the fixes in action.yml. I haven't run the action or re-run the analysis.

- **Unpinned actions:** actions/setup-python is pinned to a26af69be951a213d495a4c3e4e4022e16d87065 (v5) and actions/checkout to 11d5960a326750d5838078e36cf38b85af677262 (v4). I looked up both commit IDs rather than guessing them.
- **Script injection in 'Get latest viable commit':** inputs.requires now goes in through an env variable, INPUT_REQUIRES, and is used as "${INPUT_REQUIRES}". The script path built from TEST_INFRA_PATH and `echo $output` are now in double quotes.
- **Unsanitized step outputs:** newlines are removed from latest_viable_sha before it goes to GITHUB_OUTPUT. push_result now uses a delimiter drawn at random from /dev/urandom on each run instead of the fixed 'EOF', and `echo $push_result` is quoted.
- **One deviation from the finding's suggested fix:** for push_result, newlines become spaces rather than being deleted with `tr -d`. Upstream's unquoted echo already joined git's output lines with spaces, so this keeps the value close to what upstream produced. Deleting the newlines would have run the words of adjacent lines together. A check that looks specifically for `tr -d` may still flag this step.

