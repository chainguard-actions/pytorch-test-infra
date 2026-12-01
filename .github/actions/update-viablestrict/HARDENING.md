<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--update-viablestrict/v20261130-235633

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--update-viablestrict/v20261130-235633** was hardened automatically. 6 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

The composite action references actions by mutable tags rather than full 40-character commit SHAs: 'uses: actions/setup-python@v5' and 'uses: actions/checkout@v4'.

Locations:

- `action.yml:62`
- `action.yml:66`

### script-injection (severity: high)

Step 'Get latest viable commit' violates sub-rule (a): the expression is written straight into the run script: `--required-checks "${{ inputs.requires }}" \`. A value containing a double quote, $(...) or backticks can break out of the quotes and run arbitrary commands. Move it into an env var (e.g. REQUIRES: ${{ inputs.requires }}) and use "$REQUIRES". The same step also violates sub-rule (b): `echo $output` and `python ${TEST_INFRA_PATH}/...` expand variables without quotes.

Locations:

- `action.yml:94`
- `action.yml:98`

### script-injection (severity: high)

Step 'Push SHA to viable/strict branch' violates sub-rule (b): `echo $push_result` expands an unquoted variable. push_result holds git output built from workflow-controlled STABLE_BRANCH and LATEST_VIABLE_SHA, so it should be quoted ("$push_result").

Locations:

- `action.yml:119`

### github-env-injection (severity: high)

Step 'Get latest viable commit' runs `echo "latest_viable_sha=$output" >> "${GITHUB_OUTPUT}"`. `output` comes from a script driven by inputs.requires, and it is not passed through `printf '%s' ... | tr -d '\n\r'` before the write. A newline in it could inject extra step outputs.

Locations:

- `action.yml:97`

### github-env-injection (severity: high)

Step 'Push SHA to viable/strict branch' writes push_result to $GITHUB_OUTPUT with a fixed 'EOF' heredoc delimiter (lines 117-121) and no sanitization. push_result is git push output, which echoes the workflow-controlled STABLE_BRANCH and LATEST_VIABLE_SHA refs. A value containing a newline followed by 'EOF' could end the heredoc early and inject extra outputs. Strip newlines with `printf '%s' ... | tr -d '\n\r'` before writing.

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

I pinned actions/setup-python to a26af69b... (v5) and actions/checkout to 11d5960a... (v4). I moved inputs.requires out of the run script and into an env var called REQUIRES. I quoted the fetch_latest_green_commit.py path and the echo of the output. latest_viable_sha now has newlines stripped before it's written to GITHUB_OUTPUT. push_result now uses a random heredoc delimiter drawn from /dev/urandom, and its value is quoted. Line breaks in push_result are turned into spaces, so it stays on one line the way upstream's unquoted echo left it. I haven't run the action to test these changes.

