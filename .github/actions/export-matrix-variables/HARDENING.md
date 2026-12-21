<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--export-matrix-variables/v20261218-182821

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--export-matrix-variables/v20261218-182821** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): the env var TARGET_OS comes from inputs.target-os, which the calling workflow controls, and it is expanded without quotes in the 'Export variables' step: `if [[ ${TARGET_OS} != "linux" ]]; then` (line 33) and `if [[ ${TARGET_OS} == 'windows' ]]; then` (line 39). Word splitting does not happen inside [[ ]], but the check requires every expansion of workflow-controllable data to be double-quoted. Quote it as "${TARGET_OS}". While making that change, also quote the redirect target `>> ${RUNNER_TEMP}/github_env_${GITHUB_RUN_ID}` (lines 44 and 48).

Locations:

- `action.yml:33`
- `action.yml:39`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

I fixed the script-injection finding in action.yml (the 'Export variables' step). Not run or tested, the change is quoting only.

- **Target OS checks:** both tests now use "${TARGET_OS}" in double quotes (lines 33 and 39).
- **Output file:** both `>> ${RUNNER_TEMP}/github_env_${GITHUB_RUN_ID}` redirects now have their target in double quotes.
- **One extra change, not in the finding:** ${ADD_QUOTES_AROUND_VAR} is now written as ${ADD_QUOTES_AROUND_VAR:+"$ADD_QUOTES_AROUND_VAR"}. The script still receives `--add-quotes-around-value` when the variable is set and gets no argument at all when it is empty, same as before. That variable is only ever empty or a fixed string the step sets itself, so it was never injectable.

