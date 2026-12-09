<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--set-channel/v20261208-194157

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--set-channel/v20261208-194157** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b) violation: the step 'Set CHANNEL for tagged pushes' expands a workflow-controllable variable without double quotes: `if [[ ${GITHUB_REF_NAME} = *-rc[0-9]* ]]; then`. GITHUB_REF_NAME is the tag or branch name, and whoever pushes the ref chooses it. Inside bash `[[ ]]` the left-hand side is not word-split or glob-expanded, so in practice this cannot run injected commands. The check still requires workflow-controlled expansions to be quoted. Fix: write `"${GITHUB_REF_NAME}"` and leave the pattern on the right unquoted so it still matches as a glob.

Locations:

- `action.yml:15`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Quoted ${GITHUB_REF_NAME} on the left side of the [[ ]] test in action.yml; the glob pattern on the right is still unquoted, so it matches as before.

