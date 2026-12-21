<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--upload-benchmark-results/v20261218-182821

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--upload-benchmark-results/v20261218-182821** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Two composite steps in action.yml point at a branch instead of a full 40-character commit SHA: 'uses: pytorch/test-infra/.github/actions/setup-uv@main' (line 31) and 'uses: pytorch/test-infra/.github/actions/get-workflow-job-id@main' (line 124). Whatever is pushed to main runs next time, so a change upstream can alter or compromise this action.

Locations:

- `action.yml:31`
- `action.yml:124`

### github-env-injection (severity: high)

The 'Install dependencies' step runs 'echo "VIRTUAL_ENV=${RUNNER_TEMP}/benchmark-upload-venv" >> $GITHUB_ENV'. RUNNER_TEMP is a process env var this composite action inherits; the script doesn't set it. The value goes into $GITHUB_ENV without the required sanitization (printf '%s' ... | tr -d '\n\r'), so a newline in it could inject more environment variables. Fix: safe=$(printf '%s' "${RUNNER_TEMP}/benchmark-upload-venv" | tr -d '\n\r'); echo "VIRTUAL_ENV=$safe" >> "$GITHUB_ENV".

Locations:

- `action.yml:41`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

Pinned setup-uv and get-workflow-job-id in action.yml to e3b59b3be45ff642a9839a7295dac160e90676f5 (the upstream commit this version was built from, checked with lookup_action_sha), with a '# main' comment. The VIRTUAL_ENV value now has newlines stripped (printf '%s' ... | tr -d '\n\r') before it is written to the quoted "$GITHUB_ENV". I also stripped newlines from DEVICE_TYPE, which comes from command output, before writing it there. The DEVICE_NAME write now quotes "$GITHUB_ENV" but is not sanitized; it is always one of a few fixed words set in the script. Not run or tested.

