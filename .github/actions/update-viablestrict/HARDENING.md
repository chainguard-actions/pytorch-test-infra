<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--update-viablestrict/v20261208-132919

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--update-viablestrict/v20261208-132919** was hardened automatically. 5 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Composite action steps use mutable tag refs instead of full 40-char commit SHAs: 'uses: actions/setup-python@v5' (line 62) and 'uses: actions/checkout@v4' (line 66).

Locations:

- `action.yml:62`
- `action.yml:66`

### script-injection (severity: high)

Rule (a): step 'Get latest viable commit' puts a GitHub expression straight into the run script: '--required-checks "${{ inputs.requires }}"'. The value is substituted into the script text before bash parses it, so a crafted 'requires' input can break out of the quotes and run arbitrary commands. Move it into an env: variable (e.g. REQUIRES) and reference it as "$REQUIRES".

Locations:

- `action.yml:94`

### github-env-injection (severity: high)

Step 'Get latest viable commit' writes 'echo "latest_viable_sha=$output" >> "${GITHUB_OUTPUT}"'. $output is the result of a script driven by the untrusted inputs.requires and ClickHouse inputs, and it is written without the sanitization step printf '%s' "$output" | tr -d '\n\r'. Embedded newlines could add extra step outputs.

Locations:

- `action.yml:97`

### github-env-injection (severity: high)

Step 'Push SHA to viable/strict branch' writes $push_result to $GITHUB_OUTPUT using a fixed 'EOF' heredoc delimiter, with no printf '%s' | tr -d '\n\r' step first. push_result holds the output of 'git push origin "${LATEST_VIABLE_SHA}:${STABLE_BRANCH}"', and git echoes the branch/ref names (taken from inputs.stable-branch and a step output) into that output. Sanitize the value before writing it, or use a random delimiter.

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

Pinned actions/setup-python and actions/checkout to full commit SHAs. Moved inputs.requires into REQUIRES env var. Sanitized latest_viable_sha output with tr -d '\n\r'. Replaced the fixed 'EOF' heredoc delimiter for push_result with a random per-run delimiter from /dev/urandom, keeping the value as upstream wrote it (echo $push_result).

### Iteration 2

**Fixes applied:** github-env-injection

**Notes:**

In the 'Push SHA to viable/strict branch' step, the push_result value now goes through printf '%s' ... | tr -d '\n\r' and lands in safe_push before it is written to $GITHUB_OUTPUT inside the random heredoc delimiter. First, push_result is run through the same unquoted echo upstream used, which turns its newlines into spaces, so the output value stays as upstream wrote it. Nothing else changed.

