<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--update-viablestrict/v20261215-021312

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--update-viablestrict/v20261215-021312** was hardened automatically. 6 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): a GitHub expression is placed straight into a run: script in the 'Get latest viable commit' step: `--required-checks "${{ inputs.requires }}" \`. The value is pasted into the script text before bash parses it, so a crafted input can break out of the quotes and run commands. Fix: set it in env (e.g. REQUIRES: ${{ inputs.requires }}) and pass "$REQUIRES". The same step also violates rule (b): `echo $output` expands workflow-derived data without quotes.

Locations:

- `action.yml:94`
- `action.yml:98`

### script-injection (severity: high)

Rule (b): the 'Push SHA to viable/strict branch' step expands push_result without quotes in `echo $push_result`. push_result holds git output that includes the workflow-controlled values STABLE_BRANCH and LATEST_VIABLE_SHA. Quote it as "$push_result".

Locations:

- `action.yml:119`

### github-env-injection (severity: high)

The 'Get latest viable commit' step writes `echo "latest_viable_sha=$output" >> "${GITHUB_OUTPUT}"`. $output comes from a script run with inputs.requires and inherited ClickHouse env/inputs, and it is written without `printf '%s' "$output" | tr -d '\n\r'` first. A value containing a newline could inject extra step outputs.

Locations:

- `action.yml:97`

### github-env-injection (severity: high)

The 'Push SHA to viable/strict branch' step writes push_result (git push output that includes input-derived STABLE_BRANCH and step-output-derived LATEST_VIABLE_SHA) into $GITHUB_OUTPUT through a heredoc block (`echo $push_result` inside `{ ... } >> "${GITHUB_OUTPUT}"`). The required `printf '%s' ... | tr -d '\n\r'` step is not applied first.

Locations:

- `action.yml:121`

### unpinned-uses (severity: high)

Composite action steps reference actions by mutable tags instead of full commit SHAs: `uses: actions/setup-python@v5` (line 62) and `uses: actions/checkout@v4` (line 66).

Locations:

- `action.yml:62`
- `action.yml:66`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.requires }}" appears directly in run: block of step "Get latest viable commit"; move to env: map

Locations:

- `action.yml:94`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection, github-env-injection, unpinned-uses, static-inline-injection

**Notes:**

Pinned actions/setup-python and actions/checkout to commit SHAs. Moved inputs.requires into env REQUIRES and quoted its use. Quoted the script path, echo "$output" and the push_result output. latest_viable_sha now has newlines stripped before it goes to GITHUB_OUTPUT. push_result is still written as a heredoc, but the fixed EOF delimiter is now a random one from /dev/urandom. Its newlines become spaces first, so the value stays on one line the way upstream's unquoted echo left it.

