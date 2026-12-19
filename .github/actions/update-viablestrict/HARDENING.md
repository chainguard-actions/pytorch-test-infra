<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--update-viablestrict/v20261219-021841

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--update-viablestrict/v20261219-021841** was hardened automatically. 6 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Composite action steps reference actions by mutable tag instead of a full 40-char commit SHA: line 62 'uses: actions/setup-python@v5' and line 66 'uses: actions/checkout@v4'.

Locations:

- `action.yml:62`
- `action.yml:66`

### script-injection (severity: high)

Step 'Get latest viable commit' breaks rule (a): line 94 puts an expression straight into the run script: '--required-checks "${{ inputs.requires }}"'. A value containing '"' or '$(...)' breaks out of the quotes and runs commands. Fix: pass it through an env var (e.g. REQUIRES) and reference it as "$REQUIRES". The same step also breaks rule (b) on line 98: 'echo $output' expands the untrusted command output without quotes.

Locations:

- `action.yml:94`
- `action.yml:98`

### script-injection (severity: high)

Step 'Push SHA to viable/strict branch' breaks rule (b): line 119 'echo $push_result' expands push_result without quotes. That value is git output that includes the workflow-controlled LATEST_VIABLE_SHA and STABLE_BRANCH (from inputs.stable-branch).

Locations:

- `action.yml:119`

### github-env-injection (severity: high)

Step 'Get latest viable commit' line 97: 'echo "latest_viable_sha=$output" >> "${GITHUB_OUTPUT}"'. $output comes from a script run with the untrusted inputs.requires value, and it is written to GITHUB_OUTPUT without the printf '%s' | tr -d '\n\r' newline strip. A newline in the value can inject extra outputs.

Locations:

- `action.yml:97`

### github-env-injection (severity: high)

Step 'Push SHA to viable/strict branch' lines 118-120 write the multi-line push_result to GITHUB_OUTPUT between a fixed heredoc delimiter ('push_result<<EOF' ... 'EOF'). push_result is git output that includes the untrusted LATEST_VIABLE_SHA and STABLE_BRANCH (inputs.stable-branch) values. A line equal to 'EOF' would end the block early and inject outputs. Use a delimiter generated from /dev/urandom on each run, or strip newlines.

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

All fixes are in action.yml.
- Pinned actions/setup-python to a26af69be951a213d495a4c3e4e4022e16d87065 (# v5) and actions/checkout to 11d5960a326750d5838078e36cf38b85af677262 (# v4). Both SHAs came from lookup_action_sha.
- Moved inputs.requires out of the run script into the env var REQUIRES, used as "$REQUIRES". The script path is now quoted too.
- latest_viable_sha: newlines and carriage returns are now stripped (printf '%s' | tr -d '\n\r') before it is written to GITHUB_OUTPUT. The value is still captured with a bare assignment, so under set -e a failing script still stops the step as before. The value is now quoted when echoed.
- push_result: the fixed EOF delimiter is replaced with a new random one each run, read from /dev/urandom, and the value is quoted. One behaviour change: the old unquoted echo joined push_result into a single line, so the output used to be one line. It now keeps git's original line breaks.

