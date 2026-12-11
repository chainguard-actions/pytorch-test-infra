<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--clang-tidy-upload/v20261210-213405

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--clang-tidy-upload/v20261210-213405** was hardened automatically. 6 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the 'Check if binaries have changed' step puts ${{ inputs.platform }} and ${{ inputs.version }} straight into the run: script, e.g. `--s3-key "${{ inputs.platform }}/${{ inputs.version }}/clang-tidy"` and the same for clang-format. Because the expression is filled in before bash parses the script, the double quotes don't protect it: a value containing " or $(...) can run arbitrary commands. Fix: pass the inputs through env: variables (e.g. PLATFORM, VERSION) and reference them as "$PLATFORM/$VERSION/clang-tidy".

Locations:

- `action.yml:29`
- `action.yml:32`

### unpinned-uses (severity: high)

action.yml has uses: references pinned to mutable tags instead of 40-char commit SHAs: `uses: aws-actions/configure-aws-credentials@v4` (line 37), `uses: seemethere/upload-artifact-s3@v5` (lines 45, 54), `uses: actions/upload-artifact@v6` (lines 64, 72).

Locations:

- `action.yml:37`
- `action.yml:45`
- `action.yml:54`
- `action.yml:64`
- `action.yml:72`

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

Moved inputs.platform and inputs.version into the env: block of the 'Check if binaries have changed' step as PLATFORM and VERSION. The script now uses "$PLATFORM/$VERSION/...". Pinned aws-actions/configure-aws-credentials (v4), seemethere/upload-artifact-s3 (v5, both uses) and actions/upload-artifact (v6, both uses) to full commit SHAs found with lookup_action_sha, with the tag kept as a trailing comment. Inputs passed through with: are not shell code and were left unchanged. Nothing was run to test these changes.

