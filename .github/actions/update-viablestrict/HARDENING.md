<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--update-viablestrict/v20261203-165915

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--update-viablestrict/v20261203-165915** was hardened automatically. 6 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml references composite steps by mutable tag instead of a full commit SHA: 'uses: actions/setup-python@v5' and 'uses: actions/checkout@v4'.

Locations:

- `action.yml:62`
- `action.yml:66`

### script-injection (severity: high)

Rule (a): the 'Get latest viable commit' step puts an expression straight into the run script: '--required-checks "${{ inputs.requires }}"'. Move inputs.requires into an env: variable and expand it as "$REQUIRES". Rule (b): the step also runs 'python ${TEST_INFRA_PATH}/tools/scripts/fetch_latest_green_commit.py' and 'echo $output' without quotes. $output comes from a script that is fed the untrusted inputs.requires value.

Locations:

- `action.yml:95`
- `action.yml:99`

### script-injection (severity: high)

Rule (b): the 'Push SHA to viable/strict branch' step runs 'echo $push_result' without quotes. push_result holds git output that includes the workflow-controlled STABLE_BRANCH (inputs.stable-branch) and LATEST_VIABLE_SHA values. Quote it as "$push_result".

Locations:

- `action.yml:120`

### github-env-injection (severity: high)

The 'Get latest viable commit' step runs 'echo "latest_viable_sha=$output" >> "${GITHUB_OUTPUT}"'. $output is produced by a script that receives the untrusted inputs.requires value, and the step does not remove newlines first with printf '%s' "$output" | tr -d '\n\r'. A newline in the value could inject extra step outputs.

Locations:

- `action.yml:98`

### github-env-injection (severity: high)

The 'Push SHA to viable/strict branch' step writes push_result to $GITHUB_OUTPUT using a fixed 'EOF' heredoc delimiter, without sanitizing it. push_result is git push output that includes the workflow-controlled STABLE_BRANCH (inputs.stable-branch) and LATEST_VIABLE_SHA values. If the value contains a line reading 'EOF', it can end the block early and inject arbitrary outputs. The value is not passed through printf '%s' ... | tr -d '\n\r' before the write.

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

Pinned actions/setup-python to a26af69b… (v5) and actions/checkout to 11d5960a… (v4). Moved inputs.requires into the REQUIRES env variable and quoted the script path and $output. Newlines are now stripped from latest_viable_sha before it is written to GITHUB_OUTPUT. push_result is written with a random heredoc delimiter taken from /dev/urandom and quoted as "$push_result". Note: quoting push_result means the output keeps its line breaks, where upstream's unquoted echo joined everything onto one line.

