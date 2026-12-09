<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--clang-tidy-upload/v20261208-223425

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--clang-tidy-upload/v20261208-223425** was hardened automatically. 6 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the 'Check if binaries have changed' step puts expressions straight into the run: script. The offending lines are `--s3-key "${{ inputs.platform }}/${{ inputs.version }}/clang-tidy"` and `--s3-key "${{ inputs.platform }}/${{ inputs.version }}/clang-format"`. The double quotes don't help, because the expression is substituted into the script text before the shell reads it, so a value containing a quote or $(...) breaks out and runs commands. Fix: pass inputs.platform and inputs.version through env: variables and use them double-quoted in the script.

Locations:

- `action.yml:29`

### unpinned-uses (severity: high)

These composite action steps use mutable tags instead of 40-character commit SHAs: aws-actions/configure-aws-credentials@v4 (line 36), seemethere/upload-artifact-s3@v5 (lines 44, 53) and actions/upload-artifact@v6 (lines 63, 71).

Locations:

- `action.yml:36`
- `action.yml:44`
- `action.yml:53`
- `action.yml:63`
- `action.yml:71`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.platform }}" appears directly in run: block of step "Check if binaries have changed"; move to env: map

Locations:

- `action.yml:29`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.version }}" appears directly in run: block of step "Check if binaries have changed"; move to env: map

Locations:

- `action.yml:29`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.platform }}" appears directly in run: block of step "Check if binaries have changed"; move to env: map

Locations:

- `action.yml:32`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.version }}" appears directly in run: block of step "Check if binaries have changed"; move to env: map

Locations:

- `action.yml:32`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection, static-inline-injection, unpinned-uses

**Notes:**

Moved inputs.platform and inputs.version into the 'Check if binaries have changed' step's env: block, so the script now uses them as the quoted variables "${INPUT_PLATFORM}/${INPUT_VERSION}". Pinned three actions to full commit SHAs found with lookup_action_sha, keeping the tag as a trailing comment: aws-actions/configure-aws-credentials (v4), seemethere/upload-artifact-s3 (v5, 2 uses) and actions/upload-artifact (v6, 2 uses). The ${{ }} expressions passed through with: inputs were left alone because no shell runs them. Nothing was run to test these changes.

