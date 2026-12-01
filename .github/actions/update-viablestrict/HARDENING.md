<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--update-viablestrict/v20261130-212134

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--update-viablestrict/v20261130-212134** was hardened automatically. 6 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml composite steps reference actions by mutable tags instead of 40-char commit SHAs: 'uses: actions/setup-python@v5' and 'uses: actions/checkout@v4'.

Locations:

- `action.yml:62`
- `action.yml:66`

### script-injection (severity: high)

Step 'Get latest viable commit': (a) the expression is placed straight into the run script: '--required-checks "${{ inputs.requires }}"'. A crafted 'requires' input can break out of the quotes and run arbitrary commands. Move it into an env var (e.g. REQUIRES) and reference it as "$REQUIRES". (b) The script output, which depends on the inputs, is also expanded unquoted in 'echo $output'.

Locations:

- `action.yml:94`
- `action.yml:98`

### script-injection (severity: high)

Step 'Push SHA to viable/strict branch' (sub-rule b): 'echo $push_result' expands push_result unquoted. That value is git output containing the workflow-controlled STABLE_BRANCH and LATEST_VIABLE_SHA values. Quote it: "$push_result".

Locations:

- `action.yml:119`

### github-env-injection (severity: high)

Step 'Get latest viable commit' writes 'echo "latest_viable_sha=$output" >> "${GITHUB_OUTPUT}"'. $output comes from a script driven by untrusted inputs (inputs.requires, ClickHouse data), and nothing runs printf '%s' ... | tr -d '\n\r' on it before the write, so a newline in it could inject extra outputs.

Locations:

- `action.yml:97`

### github-env-injection (severity: high)

Step 'Push SHA to viable/strict branch' writes push_result to $GITHUB_OUTPUT through a heredoc ('echo push_result<<EOF; echo $push_result; echo EOF } >> "${GITHUB_OUTPUT}"'). push_result is git output that includes the input-derived STABLE_BRANCH and LATEST_VIABLE_SHA, and it is not passed through printf '%s' ... | tr -d '\n\r' first.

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

Pinned both actions to their commit SHAs: setup-python@a26af69b (v5) and checkout@11d5960a (v4). Moved inputs.requires out of the script and into the REQUIRES env variable, and quoted the script path. The script output is now passed through tr -d '\n\r' before it is written to GITHUB_OUTPUT, and the console echo of it is quoted. For push_result, I replaced the fixed EOF delimiter with a random one taken from /dev/urandom. Upstream's unquoted echo merged the git output onto one line; I kept that by collapsing whitespace to single spaces with tr and sed, so the push_result output looks the same as before. Nothing was run or tested.

