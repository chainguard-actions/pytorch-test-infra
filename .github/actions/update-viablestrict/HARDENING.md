<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--update-viablestrict/v20261218-031306

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--update-viablestrict/v20261218-031306** was hardened automatically. 6 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Composite action steps use mutable tag refs rather than full 40-character commit SHAs: `uses: actions/setup-python@v5` (line 62) and `uses: actions/checkout@v4` (line 66).

Locations:

- `action.yml:62`
- `action.yml:66`

### script-injection (severity: high)

Rule (a): in step 'Get latest viable commit', the expression `${{ inputs.requires }}` is placed directly in the run: script: `--required-checks "${{ inputs.requires }}" \`. The value is pasted into the script before the shell runs, so a crafted input can break out of the quotes and run commands. Move it to an env var (e.g. REQUIRES: ${{ inputs.requires }}) and use "$REQUIRES". Rule (b): the same step also has the unquoted expansion `echo $output` (line 98), and `output` comes from that input.

Locations:

- `action.yml:94`
- `action.yml:98`

### script-injection (severity: high)

Rule (b): in step 'Push SHA to viable/strict branch', the line `echo $push_result` (line 119) expands push_result without quotes. push_result holds git output that includes the workflow-controlled STABLE_BRANCH / LATEST_VIABLE_SHA values. Quote it: "$push_result".

Locations:

- `action.yml:119`

### github-env-injection (severity: high)

In step 'Get latest viable commit', `echo "latest_viable_sha=$output" >> "${GITHUB_OUTPUT}"` writes output from a script run with inputs.requires and the ClickHouse inputs to GITHUB_OUTPUT. No `printf '%s' ... | tr -d '\n\r'` step runs first, so a newline in the value could inject extra outputs.

Locations:

- `action.yml:97`

### github-env-injection (severity: high)

In step 'Push SHA to viable/strict branch', push_result is written to GITHUB_OUTPUT inside a heredoc with the FIXED delimiter 'EOF': `echo 'push_result<<EOF'` / `echo $push_result` / `echo EOF`. push_result is git push output, which includes the workflow-controlled STABLE_BRANCH and LATEST_VIABLE_SHA values. Text containing a line equal to 'EOF' would end the block early and inject outputs. Generate the delimiter from /dev/urandom or openssl rand on every run.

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
- Pinned actions/setup-python to its v5 commit a26af69b… and actions/checkout to its v4 commit 11d5960a…. Both SHAs were looked up, and the tag is kept as a trailing comment.
- 'Get latest viable commit' step: moved inputs.requires into env as REQUIRES and pass it as "$REQUIRES". Also quoted the script path. Before writing latest_viable_sha to GITHUB_OUTPUT, newlines are now stripped with printf '%s' | tr -d '\n\r'. The echo of the output is now quoted.
- 'Push SHA to viable/strict branch' step: the push_result block delimiter is now random on every run, taken from /dev/urandom. The value is written quoted, so the multi-line git output keeps its lines. Upstream's unquoted echo had joined those lines into one, so the push_result output may now span several lines.

