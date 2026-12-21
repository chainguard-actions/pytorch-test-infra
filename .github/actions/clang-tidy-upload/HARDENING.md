<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--clang-tidy-upload/v20261218-182821

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--clang-tidy-upload/v20261218-182821** was hardened automatically. 6 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the 'Check if binaries have changed' run block puts expressions straight into the shell script: --s3-key "${{ inputs.platform }}/${{ inputs.version }}/clang-tidy" and --s3-key "${{ inputs.platform }}/${{ inputs.version }}/clang-format". Move inputs.platform and inputs.version into env: variables and reference them double-quoted ("$PLATFORM", "$VERSION").

Locations:

- `action.yml:29`
- `action.yml:32`

### unpinned-uses (severity: high)

action.yml has uses: references pinned to tags, not full commit SHAs: aws-actions/configure-aws-credentials@v4 (line 37), seemethere/upload-artifact-s3@v5 (lines 45, 54), actions/upload-artifact@v6 (lines 63, 71).

Locations:

- `action.yml:37`
- `action.yml:45`
- `action.yml:54`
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

Moved inputs.platform and inputs.version into the env: block of the 'Check if binaries have changed' step as PLATFORM and VERSION, and changed the script to use "${PLATFORM}/${VERSION}/..." in double quotes. Pinned aws-actions/configure-aws-credentials@v4 (7474bc46…), seemethere/upload-artifact-s3@v5 (baba72d0…, used twice) and actions/upload-artifact@v6 (b7c566a7…, used twice) to full commit SHAs, each with the tag kept in a trailing comment. No changes have been run or tested after editing.

