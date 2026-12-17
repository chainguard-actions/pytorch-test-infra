<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--update-viablestrict/v20261217-001248

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--update-viablestrict/v20261217-001248** was hardened automatically. 6 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

The composite steps pin actions to version tags, not 40-character commit SHAs: 'uses: actions/setup-python@v5' and 'uses: actions/checkout@v4'.

Locations:

- `action.yml:62`
- `action.yml:66`

### script-injection (severity: high)

Rule (a): the 'Get latest viable commit' step puts an expression straight into the run script: '--required-checks "${{ inputs.requires }}"'. Move it into an env var and expand it double-quoted. Rule (b): the same step also expands command output unquoted in 'echo $output'. That output comes from a command run with the inputs.

Locations:

- `action.yml:94`
- `action.yml:98`

### script-injection (severity: high)

Rule (b): the 'Push SHA to viable/strict branch' step expands 'echo $push_result' unquoted. push_result holds git push output that includes LATEST_VIABLE_SHA and STABLE_BRANCH, both set from workflow inputs.

Locations:

- `action.yml:119`

### github-env-injection (severity: high)

The 'Get latest viable commit' step writes 'echo "latest_viable_sha=$output" >> "${GITHUB_OUTPUT}"'. $output is the result of a command run with inputs.requires, and the newlines are not stripped with printf '%s' ... | tr -d '\n\r' before the write.

Locations:

- `action.yml:97`

### github-env-injection (severity: high)

The 'Push SHA to viable/strict branch' step writes push_result to $GITHUB_OUTPUT between a fixed heredoc delimiter ('push_result<<EOF' ... 'EOF'). push_result is git output built from the inputs-derived STABLE_BRANCH and LATEST_VIABLE_SHA. A line equal to EOF in that value would end the block early and add extra outputs. Use a delimiter generated from /dev/urandom on every run.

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

Pinned actions/setup-python and actions/checkout to full commit SHAs, keeping the version tag as a comment. Moved inputs.requires into the INPUT_REQUIRES env var and used it double-quoted, and quoted the script path. latest_viable_sha now has newlines and carriage returns stripped before it is written to GITHUB_OUTPUT. The output and push_result echoes are now quoted. The push_result block now ends with a delimiter drawn fresh from /dev/urandom on every run instead of the fixed 'EOF'. One behaviour change: upstream's unquoted 'echo $push_result' squashed git's multi-line output onto a single line. That value is now written as-is, so the push_result output can span several lines. Anything that reads push_result expecting a single line may need a check. Nothing was tested; the changes have not been run.

