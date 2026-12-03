<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--update-viablestrict/v20261203-022143

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--update-viablestrict/v20261203-022143** was hardened automatically. 6 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

These composite steps point to mutable tags instead of 40-character commit SHAs: `uses: actions/setup-python@v5` (line 62) and `uses: actions/checkout@v4` (line 66). Pin each one to a full commit SHA.

Locations:

- `action.yml:62`
- `action.yml:66`

### script-injection (severity: high)

Step 'Get latest viable commit' breaks rule (a). The expression `${{ inputs.requires }}` is placed straight into the run script: `--required-checks "${{ inputs.requires }}" \`. The shell receives the substituted text, so a crafted input can break out of the quotes and run commands. Move it into an env variable such as REQUIRES and use "$REQUIRES". The same step also breaks rule (b): `echo $output` (line 98) expands, unquoted, a value derived from the script's output, which is computed from the input.

Locations:

- `action.yml:94`
- `action.yml:98`

### script-injection (severity: high)

Step 'Push SHA to viable/strict branch' breaks rule (b). `echo $push_result` expands `push_result` without quotes. That variable holds git output that includes the workflow-controlled STABLE_BRANCH and LATEST_VIABLE_SHA values. Quote it: "$push_result".

Locations:

- `action.yml:119`

### github-env-injection (severity: high)

Step 'Get latest viable commit' runs `echo "latest_viable_sha=$output" >> "${GITHUB_OUTPUT}"`. `output` comes from a script whose arguments include `inputs.requires`, and it is written to GITHUB_OUTPUT without `printf '%s' ... | tr -d '\n\r'` first, so a newline in it could inject extra outputs.

Locations:

- `action.yml:97`

### github-env-injection (severity: high)

Step 'Push SHA to viable/strict branch' writes `push_result` to GITHUB_OUTPUT with a heredoc whose delimiter is a fixed EOF (`echo 'push_result<<EOF'; echo $push_result; echo EOF`), and nothing sanitizes it first. `push_result` holds git push output that includes the workflow-controlled STABLE_BRANCH and LATEST_VIABLE_SHA values (from inputs.stable-branch and the steps output). A value containing a newline plus 'EOF' could inject more outputs.

Locations:

- `action.yml:117`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.requires }}" appears directly in run: block of step "Get latest viable commit"; move to env: map

Locations:

- `action.yml:94`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection, github-env-injection, static-inline-injection

**Notes:**

All the findings are fixed, all in action.yml. Nothing was run or tested.

- **Pinned actions:** actions/setup-python is pinned to commit a26af69be951a213d495a4c3e4e4022e16d87065 (v5) and actions/checkout to 11d5960a326750d5838078e36cf38b85af677262 (v4). I looked up both commit IDs rather than guessing them.
- **'Get latest viable commit' step:** the `requires` input now reaches the script through an env variable, REQUIRES, and is used as "${REQUIRES}". Newlines and carriage returns are removed from the script's output before it is written to GITHUB_OUTPUT. The echo of that output and the script path are now quoted.
- **'Push SHA to viable/strict branch' step:** the fixed EOF delimiter is replaced by a random one drawn from /dev/urandom on each run, and the value is quoted. Upstream's unquoted `echo $push_result` joined the git output onto one line. I kept that by collapsing whitespace with tr before writing, so `push_result` stays a single line as before.

The script's own `set -e` still stops the step if the Python script fails, as it did upstream.

