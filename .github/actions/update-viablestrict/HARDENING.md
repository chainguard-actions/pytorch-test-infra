<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--update-viablestrict/v20261214-225716

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--update-viablestrict/v20261214-225716** was hardened automatically. 5 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Composite steps reference actions by mutable tags instead of 40-char commit SHAs: 'uses: actions/setup-python@v5' (line 62) and 'uses: actions/checkout@v4' (line 66).

Locations:

- `action.yml:62`
- `action.yml:66`

### script-injection (severity: high)

Rule (a) violation in step 'Get latest viable commit': the expression is placed straight into the run script: '--required-checks "${{ inputs.requires }}" \'. A caller-controlled value containing quotes or $(...) would run as shell code. Pass it through an env var (e.g. REQUIRES: ${{ inputs.requires }}) and use "$REQUIRES". The same step also has unquoted expansions: 'python ${TEST_INFRA_PATH}/tools/...' and 'echo $output'. In the 'Push SHA' step (line 119), 'echo $push_result' is unquoted.

Locations:

- `action.yml:94`
- `action.yml:119`

### github-env-injection (severity: high)

Step 'Get latest viable commit' writes 'echo "latest_viable_sha=$output" >> "${GITHUB_OUTPUT}"' with no sanitization. $output is the stdout of a script that is driven by inputs.requires and by ClickHouse data from caller-supplied credentials and URL. Newlines are not removed with printf '%s' | tr -d '\n\r', so extra step outputs can be injected.

Locations:

- `action.yml:97`

### github-env-injection (severity: high)

Step 'Push SHA to viable/strict branch' writes push_result to $GITHUB_OUTPUT using a fixed 'EOF' heredoc delimiter and no sanitization. push_result is git push output that includes the workflow-controlled STABLE_BRANCH and LATEST_VIABLE_SHA values. If the content contains a line reading 'EOF' followed by key=value lines, it can end the block early and inject arbitrary outputs. Sanitize the value with printf '%s' | tr -d '\n\r' or use a random delimiter.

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

I fixed every finding in action.yml.

- **Pinned actions:** actions/setup-python and actions/checkout now point to full commit SHAs, looked up with lookup_action_sha. The original tags (v5, v4) are kept as comments.
- **Script injection:** inputs.requires is now passed through an env var, REQUIRES, and used as "$REQUIRES". The script path and the `echo $output` line are now double-quoted. Quoting `echo $output` means multi-line script output now prints as separate lines in the log.
- **latest_viable_sha output:** newlines and carriage returns are stripped (printf | tr -d '\n\r') before the value is written to GITHUB_OUTPUT.
- **push_result output:** the fixed EOF delimiter is replaced with a random one taken from /dev/urandom. Upstream's unquoted `echo $push_result` joined the git push output onto one line. I kept that by squeezing all whitespace into single spaces before writing it out, so anything reading this output gets the same one-line value as before. The `echo $push_result` line the finding flagged no longer exists.

