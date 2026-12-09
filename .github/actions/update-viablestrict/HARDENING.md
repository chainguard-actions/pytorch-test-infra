<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--update-viablestrict/v20261208-223425

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--update-viablestrict/v20261208-223425** was hardened automatically. 6 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has composite steps that point to version tags instead of 40-character commit SHAs: 'uses: actions/setup-python@v5' (line 62) and 'uses: actions/checkout@v4' (line 66).

Locations:

- `action.yml:62`
- `action.yml:66`

### script-injection (severity: high)

Rule (a), step 'Get latest viable commit': an input expression is placed directly in the run script: '--required-checks "${{ inputs.requires }}" \'. The template is substituted before bash parses the script, so a value containing quotes or $(...) can run arbitrary commands. Fix: move inputs.requires into an env: variable and use it double-quoted.

Locations:

- `action.yml:94`

### script-injection (severity: high)

Rule (b), step 'Push SHA to viable/strict branch': 'echo $push_result' expands push_result without quotes. push_result holds git push output, which includes the workflow-controlled STABLE_BRANCH and LATEST_VIABLE_SHA values. It should be double-quoted: echo "$push_result".

Locations:

- `action.yml:119`

### github-env-injection (severity: high)

Step 'Get latest viable commit': 'echo "latest_viable_sha=$output" >> "${GITHUB_OUTPUT}"' writes the script output, which is derived from inputs.requires and the ClickHouse inputs, to GITHUB_OUTPUT without first running printf '%s' "$output" | tr -d '\n\r'. If the value contains a newline, it can inject extra outputs.

Locations:

- `action.yml:97`

### github-env-injection (severity: high)

Step 'Push SHA to viable/strict branch': push_result is written to GITHUB_OUTPUT using a fixed 'EOF' heredoc delimiter, with no sanitization. push_result is git push output that echoes the workflow-controlled STABLE_BRANCH and LATEST_VIABLE_SHA values, so an attacker who controls them could end the heredoc early and inject extra outputs. Fix: sanitize the value with printf '%s' ... | tr -d '\n\r', or use a random delimiter.

Locations:

- `action.yml:117`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.requires }}" appears directly in run: block of step "Get latest viable commit"; move to env: map

Locations:

- `action.yml:94`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection, github-env-injection, static-inline-injection

**Notes:**

Pinned actions/setup-python and actions/checkout to full commit SHAs. Moved inputs.requires into the env var REQUIRES and passed it double-quoted. latest_viable_sha now has newlines stripped before it goes into GITHUB_OUTPUT. push_result is now written double-quoted between a random heredoc delimiter taken from /dev/urandom. Because of the quoting, push_result keeps git's original line breaks, where upstream's unquoted echo squashed it onto one line. Also quoted the script path and the echo of the output.

