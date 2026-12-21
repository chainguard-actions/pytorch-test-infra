<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--set-channel/v20261218-182821

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--set-channel/v20261218-182821** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b) violation: unquoted expansion of workflow-controlled data. Offending line: `if [[ ${GITHUB_REF_NAME} = *-rc[0-9]* ]]; then`. GITHUB_REF_NAME is the tag or branch name, so whoever pushes the ref controls it. Inside [[ ]] bash does not split or glob-expand the left-hand side, so this cannot actually be exploited. It still breaks the rule that untrusted expansions must be double-quoted. Fix: `[[ "${GITHUB_REF_NAME}" = *-rc[0-9]* ]]`. Leave the right-hand pattern unquoted so it still works as a pattern.

Locations:

- `action.yml:15`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Put double quotes around ${GITHUB_REF_NAME} in the [[ ]] test on line 15 of action.yml. The right-hand pattern *-rc[0-9]* is still unquoted, so the RC-suffix match works the same as before. As the finding says, this could not actually be exploited, because bash does not split or glob the left side of [[ ]]. The fix only brings the line in line with the quoting rule. Nothing was run to test it.

