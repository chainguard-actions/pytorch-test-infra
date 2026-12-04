<!-- markdownlint-disable -->

# Hardening Report: pytorch--test-infra--.github--actions--clang-tidy-upload/v20261203-172100

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **pytorch--test-infra--.github--actions--clang-tidy-upload/v20261203-172100** was hardened automatically. 6 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the 'Check if binaries have changed' step puts GitHub Actions expressions straight into its run: script. The offending lines are `--s3-key "${{ inputs.platform }}/${{ inputs.version }}/clang-tidy"` and `--s3-key "${{ inputs.platform }}/${{ inputs.version }}/clang-format"`. Input values are pasted into the script before the shell parses it, so a crafted value can run shell commands. Fix: pass the inputs through env: variables (e.g. PLATFORM, VERSION) and reference them in double quotes as "$PLATFORM/$VERSION/clang-tidy".

Locations:

- `action.yml:29`
- `action.yml:32`

### unpinned-uses (severity: high)

The composite steps use actions by tag instead of by full commit SHA: `uses: aws-actions/configure-aws-credentials@v4` (line 36), `uses: seemethere/upload-artifact-s3@v5` (lines 44, 53), `uses: actions/upload-artifact@v6` (lines 63, 71). Fix: pin each one to a 40-character commit SHA.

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

In action.yml, the 'Check if binaries have changed' step had inputs.platform and inputs.version pasted straight into its run: script. They now go through the step's env: block as PLATFORM and VERSION, and the script uses them double-quoted ("$PLATFORM/$VERSION/clang-tidy" and "$PLATFORM/$VERSION/clang-format"). I pinned each uses: reference to the full commit SHA that lookup_action_sha returned, with the original tag kept as a trailing comment: aws-actions/configure-aws-credentials v4 -> 7474bc4690e29a8392af63c5b98e7449536d5c3a, seemethere/upload-artifact-s3 v5 -> baba72d0712b404f646cebe0730933554ebce96a (2 places), actions/upload-artifact v6 -> b7c566a772e6b6bfb58ed0dc250532a479d7789f (2 places). Nothing was run to test these changes; a new analysis pass will confirm whether any findings remain.

