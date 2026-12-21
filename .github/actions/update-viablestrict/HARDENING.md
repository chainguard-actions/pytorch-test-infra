<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--update-viablestrict/v20261218-182821

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--update-viablestrict/v20261218-182821** was hardened automatically. 6 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Composite steps pin actions by mutable tag instead of a full commit SHA: 'uses: actions/setup-python@v5' and 'uses: actions/checkout@v4'.

Locations:

- `action.yml:62`
- `action.yml:66`

### script-injection (severity: high)

Step 'Get latest viable commit': (a) the expression is interpolated straight into the run script: '--required-checks "${{ inputs.requires }}"'. (b) workflow-influenced data is expanded unquoted: 'python ${TEST_INFRA_PATH}/tools/scripts/fetch_latest_green_commit.py' and 'echo $output' (output is produced from the inputs).

Locations:

- `action.yml:94`
- `action.yml:93`
- `action.yml:98`

### script-injection (severity: high)

Step 'Push SHA to viable/strict branch': (b) unquoted expansion 'echo $push_result'. push_result holds git output that contains the workflow-controlled STABLE_BRANCH and LATEST_VIABLE_SHA values.

Locations:

- `action.yml:119`

### github-env-injection (severity: high)

Step 'Get latest viable commit': 'echo "latest_viable_sha=$output" >> "${GITHUB_OUTPUT}"' writes the output of a command run with inputs.requires to GITHUB_OUTPUT without first sanitizing it with printf '%s' ... | tr -d '\n\r'.

Locations:

- `action.yml:97`

### github-env-injection (severity: high)

Step 'Push SHA to viable/strict branch': push_result (git output that includes the workflow-controlled STABLE_BRANCH/LATEST_VIABLE_SHA) is written to GITHUB_OUTPUT between a fixed heredoc delimiter ('push_result<<EOF' ... 'EOF'). A value containing a line equal to EOF can inject extra outputs. Use a random delimiter from /dev/urandom.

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

Pinned actions/setup-python and actions/checkout to full commit SHAs. Moved inputs.requires into env (INPUT_REQUIRES) and quoted the script path and echo of output. latest_viable_sha is now stripped of newlines with tr -d '\n\r' before it is written to GITHUB_OUTPUT. push_result is now written between a random heredoc delimiter taken from /dev/urandom and is echoed quoted. One behaviour change: upstream's unquoted echo joined push_result onto a single line, and now its original line breaks are kept.

