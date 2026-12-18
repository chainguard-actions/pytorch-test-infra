<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--update-viablestrict/v20261215-213929

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--update-viablestrict/v20261215-213929** was hardened automatically. 6 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Composite action steps use mutable tag refs instead of full commit SHAs: `uses: actions/setup-python@v5` and `uses: actions/checkout@v4`.

Locations:

- `action.yml:62`
- `action.yml:66`

### script-injection (severity: high)

Step 'Get latest viable commit': (a) the expression is placed straight into the run script: `--required-checks "${{ inputs.requires }}" \`. (b) Variables are expanded without quotes: `python ${TEST_INFRA_PATH}/tools/scripts/fetch_latest_green_commit.py` and `echo $output`, where $output comes from running a command on untrusted input.

Locations:

- `action.yml:94`
- `action.yml:93`
- `action.yml:98`

### script-injection (severity: high)

Step 'Push SHA to viable/strict branch': (b) a variable is expanded without quotes: `echo $push_result`. $push_result is git output that depends on the inputs STABLE_BRANCH and LATEST_VIABLE_SHA.

Locations:

- `action.yml:119`

### github-env-injection (severity: high)

Step 'Get latest viable commit': `echo "latest_viable_sha=$output" >> "${GITHUB_OUTPUT}"` writes $output to GITHUB_OUTPUT without first stripping newlines with `printf '%s' ... | tr -d '\n\r'`. $output comes from a script that is given inputs.requires.

Locations:

- `action.yml:97`

### github-env-injection (severity: high)

Step 'Push SHA to viable/strict branch': push_result is written to GITHUB_OUTPUT as a multi-line value between a fixed heredoc delimiter (`echo 'push_result<<EOF'` ... `echo EOF`). The value is git push output that depends on the inputs stable-branch and latest SHA. A line equal to 'EOF' in that output ends the block early and can inject extra outputs. The delimiter needs to be random (for example, read from /dev/urandom).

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
- unpinned-uses: pinned actions/setup-python to the full commit SHA for v5 (a26af69…) and actions/checkout to the full commit SHA for v4 (11d5960…). Both SHAs came from lookup_action_sha, and the tag is kept as a trailing comment.
- script-injection / static-inline-injection: moved inputs.requires into env as REQUIRED_CHECKS, so the script now refers to "$REQUIRED_CHECKS" instead of the expression. Quoted the script path built from TEST_INFRA_PATH, and the echo of $output and $push_result.
- github-env-injection: newlines and carriage returns are stripped from latest_viable_sha before it goes to GITHUB_OUTPUT. push_result now uses a heredoc delimiter drawn at random from /dev/urandom on each run. Its multi-line value is written quoted and left unchanged.
- One visible change: push_result used to be echoed unquoted, which squashed git push's output onto a single line. Now that it's quoted, the output keeps its line breaks.

