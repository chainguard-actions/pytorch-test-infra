<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--update-viablestrict/v20261201-041850

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--update-viablestrict/v20261201-041850** was hardened automatically. 6 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has composite steps that point to mutable tags instead of full 40-character commit SHAs: 'uses: actions/setup-python@v5' (line 62) and 'uses: actions/checkout@v4' (line 66).

Locations:

- `action.yml:62`
- `action.yml:66`

### script-injection (severity: high)

Step 'Get latest viable commit' breaks rule (a): an expression is written straight into the run script: '--required-checks "${{ inputs.requires }}" \'. Anyone who controls the 'requires' input can close the quote and run their own shell commands. It also breaks rule (b): 'echo $output' (line 98) expands unquoted a value made by a script that was fed that input.

Locations:

- `action.yml:94`
- `action.yml:98`

### script-injection (severity: high)

Step 'Push SHA to viable/strict branch' breaks rule (b): 'echo $push_result' expands git push output unquoted. That output includes the workflow-controlled STABLE_BRANCH and LATEST_VIABLE_SHA values, so the shell splits it on whitespace and expands glob characters in it.

Locations:

- `action.yml:119`

### github-env-injection (severity: high)

Step 'Get latest viable commit' runs 'echo "latest_viable_sha=$output" >> "${GITHUB_OUTPUT}"'. $output comes from a script fed the untrusted inputs.requires value, and nothing runs printf '%s' ... | tr -d '\n\r' on it first. A newline in the value would let it add extra output entries.

Locations:

- `action.yml:97`

### github-env-injection (severity: high)

Step 'Push SHA to viable/strict branch' writes push_result, the output of 'git push origin "${LATEST_VIABLE_SHA}:${STABLE_BRANCH}"', into $GITHUB_OUTPUT inside a fixed 'EOF' heredoc delimiter, with no sanitization. That output can echo back workflow-controlled values (the stable-branch input and a step output). Because the delimiter is fixed, a value containing a line that says 'EOF' could end the block early and add extra outputs.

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

I fixed every finding in action.yml. Nothing was run or tested.

- **unpinned-uses:** I pinned actions/setup-python to a26af69be951a213d495a4c3e4e4022e16d87065 (v5) and actions/checkout to 11d5960a326750d5838078e36cf38b85af677262 (v4). I got both SHAs from the SHA lookup tool.
- **script-injection and static-inline-injection:** The `inputs.requires` value now reaches the step through an env var, INPUT_REQUIRES, and is passed to the script in double quotes. I also quoted the script path and changed `echo $output` to `echo "$output"`.
- **github-env-injection (latest viable commit):** Newlines are now removed from the commit value before it is written to GITHUB_OUTPUT.
- **github-env-injection (push result):** The fixed `EOF` marker is now a random one from /dev/urandom, so the push output can't end the block early.
- **Push result format:** Upstream's unquoted `echo $push_result` put the whole output on one line with single spaces. To keep that format without unquoted expansion, I squeeze the whitespace with `tr` and `sed`, then write it with `printf '%s\n'`. One small difference: upstream's unquoted echo could also expand `*` or `?` characters into file names. This version doesn't, which shouldn't matter for git push output.

