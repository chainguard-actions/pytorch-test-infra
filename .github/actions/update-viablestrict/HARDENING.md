<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--update-viablestrict/v20261203-172100

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--update-viablestrict/v20261203-172100** was hardened automatically. 5 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Composite action steps pin actions to mutable tags instead of full commit SHAs: 'uses: actions/setup-python@v5' (line 62) and 'uses: actions/checkout@v4' (line 66).

Locations:

- `action.yml:62`
- `action.yml:66`

### script-injection (severity: high)

Rule (a): step 'Get latest viable commit' puts an expression straight into the run: script: '--required-checks "${{ inputs.requires }}" \'. The input is substituted into the shell text before bash runs, so a value containing a quote followed by $(...) or ; runs commands. Fix: move the value into env (e.g. REQUIRES: ${{ inputs.requires }}) and reference it as "$REQUIRES".

Locations:

- `action.yml:94`

### github-env-injection (severity: high)

Step 'Get latest viable commit' writes 'echo "latest_viable_sha=$output" >> "${GITHUB_OUTPUT}"'. $output comes from a script that is driven by inputs.requires and by data returned from ClickHouse. It is not sanitized with printf '%s' ... | tr -d '\n\r' before the write, so a newline in the value can inject extra step outputs.

Locations:

- `action.yml:97`

### github-env-injection (severity: high)

Step 'Push SHA to viable/strict branch' writes $push_result into $GITHUB_OUTPUT through a heredoc ('echo 'push_result<<EOF'; echo $push_result; echo EOF' >> "${GITHUB_OUTPUT}"). $push_result is git push output that includes the workflow-controlled values STABLE_BRANCH (inputs.stable-branch) and LATEST_VIABLE_SHA (a step output). It is not sanitized with printf '%s' ... | tr -d '\n\r' before the write.

Locations:

- `action.yml:116`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.requires }}" appears directly in run: block of step "Get latest viable commit"; move to env: map

Locations:

- `action.yml:94`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection, static-inline-injection, github-env-injection

**Notes:**

Pinned actions/setup-python to a26af69 (v5) and actions/checkout to 11d5960 (v4). Moved inputs.requires into env as REQUIRES, and the script now uses it as "$REQUIRES". latest_viable_sha now has newlines and carriage returns stripped before it is written to GITHUB_OUTPUT. push_result also has newlines stripped. Upstream's unquoted 'echo $push_result' already joined its lines onto one, so the output value is unchanged. push_result is now written between a random delimiter made from /dev/urandom on each run, instead of the fixed EOF. I didn't run anything to test these changes.

