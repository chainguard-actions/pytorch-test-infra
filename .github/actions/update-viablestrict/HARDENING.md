<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--update-viablestrict/v20261130-221525

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--update-viablestrict/v20261130-221525** was hardened automatically. 6 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has composite steps that reference actions by mutable tag instead of a full 40-char commit SHA: 'uses: actions/setup-python@v5' (line 62) and 'uses: actions/checkout@v4' (line 66).

Locations:

- `action.yml:62`
- `action.yml:66`

### script-injection (severity: high)

Rule (a) is violated in step 'Get latest viable commit'. The line '--required-checks "${{ inputs.requires }}" \' puts an input expression directly into the run script, so a value containing a quote or $(...) can run commands. Rule (b) is also violated: 'echo $output' (line 98) expands the script output unquoted, and that output comes from workflow-controlled input. Fix: move inputs.requires into an env var (e.g. REQUIRES) and use "$REQUIRES", then quote "$output".

Locations:

- `action.yml:94`
- `action.yml:98`

### script-injection (severity: high)

Rule (b) is violated in step 'Push SHA to viable/strict branch'. 'echo $push_result' (line 119) expands git push output unquoted. That output includes the workflow-controlled STABLE_BRANCH and LATEST_VIABLE_SHA values. Fix: use "$push_result".

Locations:

- `action.yml:119`

### github-env-injection (severity: high)

Step 'Get latest viable commit' writes 'echo "latest_viable_sha=$output" >> "${GITHUB_OUTPUT}"' without running printf '%s' ... | tr -d '\n\r' first. $output is derived from inputs.requires and from the ClickHouse data the script reads, so a newline in it can inject extra step outputs.

Locations:

- `action.yml:97`

### github-env-injection (severity: high)

Step 'Push SHA to viable/strict branch' writes $push_result to $GITHUB_OUTPUT through an 'EOF' heredoc block without sanitizing it first. push_result is git output that includes the workflow-controlled inputs.stable-branch and the previous step's output (LATEST_VIABLE_SHA). An 'EOF' line or newlines in it can end the block early and inject extra outputs. Fix: sanitize the value first, or use a random delimiter plus tr -d '\r'.

Locations:

- `action.yml:116`
- `action.yml:118`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.requires }}" appears directly in run: block of step "Get latest viable commit"; move to env: map

Locations:

- `action.yml:94`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection, github-env-injection, static-inline-injection

**Notes:**

I fixed all six findings, all in action.yml. Nothing has been run or tested yet.

- **Pinned actions:** actions/setup-python is now pinned to commit a26af69be951a213d495a4c3e4e4022e16d87065 (v5) and actions/checkout to 11d5960a326750d5838078e36cf38b85af677262 (v4). I looked both up rather than guessing them.
- **Input in the run script:** inputs.requires now comes in through an env var, REQUIRES, and is passed as "$REQUIRES". I also quoted the path to the Python script.
- **latest_viable_sha output:** newlines and carriage returns are stripped before the value is written. The debug echo now prints "$output" quoted.
- **push_result output:** the block delimiter is now random on each run (from /dev/urandom) instead of the fixed 'EOF', so a line in the git output can no longer end the block early.

One choice to check on push_result: I kept it a single line rather than quoting it as the finding suggested. Upstream's unquoted echo squashed all whitespace in the git push output, newlines included, into single spaces, so the output has always been one line. I reproduce that with tr/sed. Quoting it instead would turn the output into several lines, which could change what anything reading push_result sees.

