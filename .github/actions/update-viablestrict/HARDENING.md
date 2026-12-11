<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--update-viablestrict/v20261211-003156

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--update-viablestrict/v20261211-003156** was hardened automatically. 6 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Composite action steps reference actions by mutable tag instead of a full 40-character commit SHA: line 61 'uses: actions/setup-python@v5' and line 65 'uses: actions/checkout@v4'.

Locations:

- `action.yml:61`
- `action.yml:65`

### script-injection (severity: high)

Rule (a) broken in the 'Get latest viable commit' step: line 93 '--required-checks "${{ inputs.requires }}"' puts an input expression straight into the run: script, so a caller-supplied value can break out of the quotes and run shell commands. Move it into an env: variable and expand it double-quoted. Rule (b) is also broken on line 97, 'echo $output', where the script output is expanded without quotes.

Locations:

- `action.yml:93`
- `action.yml:97`

### script-injection (severity: high)

Rule (b) broken in the 'Push SHA to viable/strict branch' step: line 118 'echo $push_result' expands push_result without quotes. That value is git push output, which includes the workflow-controlled LATEST_VIABLE_SHA and STABLE_BRANCH. Quote it as "$push_result".

Locations:

- `action.yml:118`

### github-env-injection (severity: high)

Line 96, 'echo "latest_viable_sha=$output" >> "${GITHUB_OUTPUT}"', writes the output of fetch_latest_green_commit.py to GITHUB_OUTPUT without first running printf '%s' ... | tr -d '\n\r'. That output is derived from inputs.requires and ClickHouse data, so a value containing a newline could add extra outputs.

Locations:

- `action.yml:96`

### github-env-injection (severity: high)

Lines 116-120 write push_result to GITHUB_OUTPUT using a fixed 'EOF' heredoc delimiter with no sanitization. push_result is git push output that echoes the workflow-controlled STABLE_BRANCH (inputs.stable-branch) and LATEST_VIABLE_SHA, so a value containing a newline plus 'EOF' could inject extra outputs. Clean the value with printf '%s' | tr -d '\n\r' or use a random delimiter.

Locations:

- `action.yml:116`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.requires }}" appears directly in run: block of step "Get latest viable commit"; move to env: map

Locations:

- `action.yml:94`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection, github-env-injection, static-inline-injection

**Notes:**

All changes are in action.yml.

- **Pinned actions:** actions/setup-python is now pinned to commit a26af69b (v5) and actions/checkout to 11d5960a (v4). Both SHAs came from lookup_action_sha.
- **Injection through `inputs.requires`:** the input now reaches the script through a `REQUIRES` env var, used as "${REQUIRES}" on the command line instead of being pasted into the shell text.
- **`latest_viable_sha` output:** the script output is captured as before (so `set -e` still stops the step if the script fails), then newlines are stripped with printf/tr before it is written to GITHUB_OUTPUT. The echo is now quoted.
- **`push_result` output:** the fixed 'EOF' delimiter is replaced with a random one built from /dev/urandom on each run, and the value is written quoted. Newlines are kept because this is a multi-line output.

One behaviour change: `push_result` now keeps the git push output's line breaks. Before, the unquoted echo joined everything onto one line. Nothing was run to test these changes.

