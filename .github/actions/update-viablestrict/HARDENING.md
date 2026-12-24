<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--update-viablestrict/v20261223-191820

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--update-viablestrict/v20261223-191820** was hardened automatically. 6 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Composite action steps reference actions by mutable tag instead of full 40-char commit SHA: 'uses: actions/setup-python@v5' and 'uses: actions/checkout@v4'.

Locations:

- `action.yml:62`
- `action.yml:66`

### script-injection (severity: high)

Rule (a): step 'Get latest viable commit' interpolates an expression directly into the run script: '--required-checks "${{ inputs.requires }}" \'. A value containing a double quote and shell syntax can inject commands. Move it into an env var and use "$REQUIRES". Rule (b) also applies: the same step has an unquoted 'echo $output', and output comes from a command run on input data.

Locations:

- `action.yml:94`
- `action.yml:98`

### script-injection (severity: high)

Rule (b): step 'Push SHA to viable/strict branch' expands $push_result unquoted ('echo $push_result'). push_result holds git output that includes the input-controlled STABLE_BRANCH and LATEST_VIABLE_SHA values, so it is workflow-controlled data.

Locations:

- `action.yml:119`

### github-env-injection (severity: high)

Step 'Get latest viable commit' writes 'echo "latest_viable_sha=$output" >> "${GITHUB_OUTPUT}"'. $output is the output of a script run with inputs.requires, and it is written without the printf '%s' ... | tr -d '\n\r' step first. A newline in the value can inject extra outputs.

Locations:

- `action.yml:97`

### github-env-injection (severity: high)

Step 'Push SHA to viable/strict branch' writes $push_result to GITHUB_OUTPUT between a FIXED heredoc delimiter ('echo 'push_result<<EOF'' ... 'echo EOF'). push_result is git push output that includes the input-controlled branch and SHA values. If the value contains a line equal to EOF, the block ends early and any lines after it become new outputs. Use a random delimiter from /dev/urandom, openssl rand or uuidgen.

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

All changes are in action.yml. Pinned actions/setup-python to a26af69be951a213d495a4c3e4e4022e16d87065 (# v5) and actions/checkout to 11d5960a326750d5838078e36cf38b85af677262 (# v4); both SHAs came from lookup_action_sha. Moved inputs.requires into a REQUIRES env var, which the script now reads as "$REQUIRES". The script path is now quoted too. Newlines are stripped from the latest_viable_sha value before it goes to GITHUB_OUTPUT. The echo of $output and the echo of $push_result are now quoted. The push_result block now uses a random delimiter from /dev/urandom instead of the fixed EOF. One behaviour change: upstream's unquoted echo squashed the git output onto one line, so push_result now keeps git push's original line breaks. Nothing was run or tested after the edits.

