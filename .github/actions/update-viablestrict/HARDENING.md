<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--update-viablestrict/v20261210-213405

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--update-viablestrict/v20261210-213405** was hardened automatically. 6 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Composite action steps reference actions by mutable tag instead of a full 40-char commit SHA: `uses: actions/setup-python@v5` (line 62) and `uses: actions/checkout@v4` (line 66).

Locations:

- `action.yml:62`
- `action.yml:66`

### script-injection (severity: high)

Rule (a): step 'Get latest viable commit' puts an expression straight into the run script: `--required-checks "${{ inputs.requires }}" \`. The caller controls inputs.requires, and the value is pasted into the script before bash parses it, so it can break out of the quotes and run commands. Fix: move it to an env var (e.g. REQUIRES: ${{ inputs.requires }}) and use "$REQUIRES". Rule (b): the same step expands untrusted data without quotes in `echo $output` (line 99), and so does `python ${TEST_INFRA_PATH}/...` (line 94).

Locations:

- `action.yml:95`
- `action.yml:99`

### script-injection (severity: high)

Rule (b): step 'Push SHA to viable/strict branch' expands untrusted data without quotes in `echo $push_result`. push_result is git output that includes the input-controlled LATEST_VIABLE_SHA and STABLE_BRANCH values, so the unquoted expansion is open to word splitting and glob expansion. Quote it as "$push_result".

Locations:

- `action.yml:120`

### github-env-injection (severity: high)

Step 'Get latest viable commit' writes `echo "latest_viable_sha=$output" >> "${GITHUB_OUTPUT}"`. $output comes from a script run with the untrusted inputs.requires value, and it isn't passed through `printf '%s' ... | tr -d '\n\r'` before the write. A newline in it could add extra step outputs.

Locations:

- `action.yml:98`

### github-env-injection (severity: high)

Step 'Push SHA to viable/strict branch' writes push_result to $GITHUB_OUTPUT with a fixed heredoc delimiter (`echo 'push_result<<EOF'; echo $push_result; echo EOF } >> "${GITHUB_OUTPUT}"`). push_result is git output built from the input-controlled STABLE_BRANCH and LATEST_VIABLE_SHA, and it isn't sanitized with `printf '%s' ... | tr -d '\n\r'` first. That allows output-file injection, for example by ending the heredoc early.

Locations:

- `action.yml:117`
- `action.yml:122`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.requires }}" appears directly in run: block of step "Get latest viable commit"; move to env: map

Locations:

- `action.yml:94`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection, github-env-injection, static-inline-injection

**Notes:**

All the findings are fixed, all in `action.yml`. Nothing has been run or tested yet.

- **Unpinned actions:** `actions/setup-python` and `actions/checkout` now point to full commit SHAs that I looked up for v5 and v4. Each line keeps the tag as a comment.
- **Unsafe `inputs.requires`:** the value no longer goes straight into the script. It now goes through an env var, `REQUIRES`, and is used as `"${REQUIRES}"`. I also quoted the script path (`${TEST_INFRA_PATH}/...`) and `echo "$output"`.
- **Writing `latest_viable_sha`:** line breaks are now removed from the value with `printf '%s' | tr -d '\n\r'` before it is written to the step outputs. It is stored in a separate variable first, so if the Python script fails the step still stops, as it did before.
- **Writing `push_result`:** the value is quoted. The block it's written in now ends with a marker that is random on every run (made from `/dev/urandom`) instead of the fixed `EOF`, so text in the git output can't end the block early.

One behaviour change: because `push_result` is now quoted, the `push_result` output keeps git's original line breaks. Before, the unquoted `echo` squashed everything onto one line. Anything that reads that output and expects a single line will now get several.

